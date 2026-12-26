import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Habit, HabitRecord, ThemePreference } from '../model/HabitModels';
import { createStarterHabits } from '../model/HabitTemplates';
import { getTodayKey, shiftDateKey } from '../utils/DateUtils';

const DOMAIN = 0x0001;
const STORE_NAME = 'lumistreak_store_v1';
const KEY_HABITS = 'habits_json';
const KEY_RECORDS = 'records_json';
const KEY_THEME = 'theme_pref';
const KEY_INITIALIZED = 'seeded_v1';

/**
 * Local-first persistence repository powered by HarmonyOS @kit.ArkData Preferences.
 */
export class HabitRepository {
  private static instance: HabitRepository | null = null;
  private pref: preferences.Preferences | null = null;
  private habits: Habit[] = [];
  private records: HabitRecord[] = [];
  private themePref: ThemePreference = 'system';

  static getInstance(): HabitRepository {
    if (!HabitRepository.instance) {
      HabitRepository.instance = new HabitRepository();
    }
    return HabitRepository.instance;
  }

  async init(context: common.Context): Promise<void> {
    try {
      this.pref = await preferences.getPreferences(context, STORE_NAME);
      const isSeeded = await this.pref.get(KEY_INITIALIZED, false) as boolean;
      if (!isSeeded) {
        this.seedDemoData();
        await this.persistAll();
        await this.pref.put(KEY_INITIALIZED, true);
        await this.pref.flush();
      } else {
        await this.loadFromStore();
      }
    } catch (err) {
      hilog.error(DOMAIN, 'LumiStreak', 'HabitRepository init error: %{public}s', JSON.stringify(err));
      if (this.habits.length === 0) {
        this.seedDemoData();
      }
    }
  }

  private async loadFromStore(): Promise<void> {
    if (!this.pref) {
      return;
    }
    try {
      const habitsRaw = await this.pref.get(KEY_HABITS, '[]') as string;
      const recordsRaw = await this.pref.get(KEY_RECORDS, '[]') as string;
      const themeRaw = await this.pref.get(KEY_THEME, 'system') as string;

      this.habits = JSON.parse(habitsRaw) as Habit[];
      this.records = JSON.parse(recordsRaw) as HabitRecord[];
      if (themeRaw === 'light' || themeRaw === 'dark' || themeRaw === 'system') {
        this.themePref = themeRaw;
      }
    } catch (e) {
      hilog.warn(DOMAIN, 'LumiStreak', 'Store load fallback to starter data: %{public}s', JSON.stringify(e));
      this.seedDemoData();
    }
  }

  private async persistAll(): Promise<void> {
    if (!this.pref) {
      return;
    }
    try {
      await this.pref.put(KEY_HABITS, JSON.stringify(this.habits));
      await this.pref.put(KEY_RECORDS, JSON.stringify(this.records));
      await this.pref.put(KEY_THEME, this.themePref);
      await this.pref.flush();
    } catch (err) {
      hilog.error(DOMAIN, 'LumiStreak', 'persistAll failed: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * Seeds realistic starter habits and a tasteful 14-day history so the user
   * experiences the Luminous Orbital rings, heatmap, and rhythm chart immediately.
   */
  private seedDemoData(): void {
    const todayKey = getTodayKey();
    this.habits = createStarterHabits(todayKey);
    this.records = [];
    const nowMs = Date.now();

    // Create a natural, realistic 21-day historical rhythm
    for (let d = 1; d <= 21; d++) {
      const dk = shiftDateKey(todayKey, -d);
      for (let i = 0; i < this.habits.length; i++) {
        const h = this.habits[i];
        // Deterministic pattern that creates realistic streaks (e.g. 5~12 days)
        const seed = (d * 7 + i * 13) % 10;
        const done = d <= 4 ? (i < 4 || seed > 2) : (seed > 3);
        if (done) {
          this.records.push({
            habitId: h.id,
            dateKey: dk,
            value: h.targetValue,
            completed: true,
            updatedAt: nowMs - d * 86400000
          });
        }
      }
    }

    // Give today a welcoming partial head start (2 completed, 1 in-progress)
    this.records.push({
      habitId: 'habit_water',
      dateKey: todayKey,
      value: 4,
      completed: false,
      updatedAt: nowMs
    });
    this.records.push({
      habitId: 'habit_meditate',
      dateKey: todayKey,
      value: 10,
      completed: true,
      updatedAt: nowMs
    });
    this.records.push({
      habitId: 'habit_walk',
      dateKey: todayKey,
      value: 1,
      completed: true,
      updatedAt: nowMs
    });
  }

  getHabits(): Habit[] {
    return this.habits.slice();
  }

  getRecords(): HabitRecord[] {
    return this.records.slice();
  }

  getThemePreference(): ThemePreference {
    return this.themePref;
  }

  async setThemePreference(pref: ThemePreference): Promise<void> {
    this.themePref = pref;
    await this.persistAll();
  }

  async addHabit(habit: Habit): Promise<void> {
    this.habits.push(habit);
    await this.persistAll();
  }

  async updateHabit(updated: Habit): Promise<void> {
    for (let i = 0; i < this.habits.length; i++) {
      if (this.habits[i].id === updated.id) {
        this.habits[i] = updated;
        break;
      }
    }
    await this.persistAll();
  }

  async deleteHabit(habitId: string): Promise<void> {
    this.habits = this.habits.filter((h: Habit) => h.id !== habitId);
    this.records = this.records.filter((r: HabitRecord) => r.habitId !== habitId);
    await this.persistAll();
  }

  /**
   * Smart 1-tap progression:
   * - For 'check': toggles 0 <-> 1
   * - For 'count': increments by 1 up to targetValue; tapping again at target resets to 0
   * - For 'timer': quick-logs 5 minutes per tap (or opens focus timer sheet)
   */
  async tapProgress(habit: Habit, dateKey: string): Promise<HabitRecord> {
    const idx = this.findRecordIndex(habit.id, dateKey);
    let nextValue = 0;
    if (idx < 0) {
      nextValue = habit.kind === 'timer' ? Math.min(habit.targetValue, 5) : 1;
    } else {
      const current = this.records[idx].value;
      if (current >= habit.targetValue) {
        nextValue = 0;
      } else if (habit.kind === 'timer') {
        nextValue = Math.min(habit.targetValue, current + 5);
      } else {
        nextValue = Math.min(habit.targetValue, current + 1);
      }
    }
    return this.setHabitValue(habit, dateKey, nextValue);
  }

  async setHabitValue(habit: Habit, dateKey: string, value: number): Promise<HabitRecord> {
    const clamped = Math.max(0, value);
    const completed = clamped >= habit.targetValue;
    const record: HabitRecord = {
      habitId: habit.id,
      dateKey,
      value: clamped,
      completed,
      updatedAt: Date.now()
    };
    const idx = this.findRecordIndex(habit.id, dateKey);
    if (idx >= 0) {
      this.records[idx] = record;
    } else {
      this.records.push(record);
    }
    await this.persistAll();
    return record;
  }

  async addTimerMinutes(habit: Habit, dateKey: string, minutes: number): Promise<HabitRecord> {
    const idx = this.findRecordIndex(habit.id, dateKey);
    const current = idx >= 0 ? this.records[idx].value : 0;
    return this.setHabitValue(habit, dateKey, current + Math.max(1, minutes));
  }

  async resetDemoData(): Promise<void> {
    this.seedDemoData();
    await this.persistAll();
  }

  exportSummaryText(): string {
    const today = getTodayKey();
    const lines: string[] = [
      `鸿光习惯 · LumiStreak 数据快照 (${today})`,
      `当前追踪习惯：${this.habits.length} 项`,
      `历史打卡记录：${this.records.length} 条`,
      '---'
    ];
    for (let i = 0; i < this.habits.length; i++) {
      const h = this.habits[i];
      lines.push(`${h.glyph} ${h.title} · 目标 ${h.targetValue} ${h.unit}`);
    }
    return lines.join('\n');
  }

  private findRecordIndex(habitId: string, dateKey: string): number {
    for (let i = 0; i < this.records.length; i++) {
      if (this.records[i].habitId === habitId && this.records[i].dateKey === dateKey) {
        return i;
      }
    }
    return -1;
  }
}
