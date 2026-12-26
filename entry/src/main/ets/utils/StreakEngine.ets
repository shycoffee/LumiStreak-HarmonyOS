import {
  DailySummary,
  DayRhythmPoint,
  GlobalInsights,
  Habit,
  HabitProgressView,
  HabitRecord,
  HeatmapCell
} from '../model/HabitModels';
import { getPastDateKeys, getWeekdayShort, shiftDateKey } from './DateUtils';

/**
 * Pure, deterministic streak & analytics engine for LumiStreak.
 * Designed to be 100% side-effect free and unit-testable.
 */
export class StreakEngine {
  static buildRecordMap(records: HabitRecord[]): Map<string, HabitRecord> {
    const map = new Map<string, HabitRecord>();
    for (let i = 0; i < records.length; i++) {
      const r = records[i];
      map.set(`${r.habitId}__${r.dateKey}`, r);
    }
    return map;
  }

  static isHabitCompletedOn(
    habit: Habit,
    dateKey: string,
    recordMap: Map<string, HabitRecord>
  ): boolean {
    const rec = recordMap.get(`${habit.id}__${dateKey}`);
    if (!rec) {
      return false;
    }
    return rec.completed || rec.value >= habit.targetValue;
  }

  static getHabitValueOn(
    habitId: string,
    dateKey: string,
    recordMap: Map<string, HabitRecord>
  ): number {
    const rec = recordMap.get(`${habitId}__${dateKey}`);
    return rec ? rec.value : 0;
  }

  /**
   * Computes current active streak ending today (or yesterday if today isn't completed yet).
   */
  static computeCurrentStreak(
    habit: Habit,
    todayKey: string,
    recordMap: Map<string, HabitRecord>
  ): number {
    let cursor = todayKey;
    if (!StreakEngine.isHabitCompletedOn(habit, cursor, recordMap)) {
      cursor = shiftDateKey(todayKey, -1);
      if (!StreakEngine.isHabitCompletedOn(habit, cursor, recordMap)) {
        return 0;
      }
    }

    let streak = 0;
    for (let guard = 0; guard < 1000; guard++) {
      if (StreakEngine.isHabitCompletedOn(habit, cursor, recordMap)) {
        streak++;
        cursor = shiftDateKey(cursor, -1);
      } else {
        break;
      }
    }
    return streak;
  }

  /**
   * Computes best consecutive streak across all recorded history for a habit.
   */
  static computeBestStreak(habit: Habit, records: HabitRecord[]): number {
    const completedDates: string[] = [];
    for (let i = 0; i < records.length; i++) {
      const r = records[i];
      if (r.habitId === habit.id && (r.completed || r.value >= habit.targetValue)) {
        if (completedDates.indexOf(r.dateKey) < 0) {
          completedDates.push(r.dateKey);
        }
      }
    }
    if (completedDates.length === 0) {
      return 0;
    }
    completedDates.sort();

    let best = 1;
    let run = 1;
    for (let i = 1; i < completedDates.length; i++) {
      const expectedNext = shiftDateKey(completedDates[i - 1], 1);
      if (completedDates[i] === expectedNext) {
        run++;
        if (run > best) {
          best = run;
        }
      } else {
        run = 1;
      }
    }
    return best;
  }

  static countTotalCompletedDays(habit: Habit, records: HabitRecord[]): number {
    let count = 0;
    const seen = new Set<string>();
    for (let i = 0; i < records.length; i++) {
      const r = records[i];
      if (r.habitId === habit.id && (r.completed || r.value >= habit.targetValue)) {
        if (!seen.has(r.dateKey)) {
          seen.add(r.dateKey);
          count++;
        }
      }
    }
    return count;
  }

  static buildHabitProgressList(
    habits: Habit[],
    records: HabitRecord[],
    todayKey: string
  ): HabitProgressView[] {
    const recordMap = StreakEngine.buildRecordMap(records);
    const list: HabitProgressView[] = [];
    for (let i = 0; i < habits.length; i++) {
      const h = habits[i];
      if (h.archived) {
        continue;
      }
      const todayValue = StreakEngine.getHabitValueOn(h.id, todayKey, recordMap);
      const safeTarget = h.targetValue > 0 ? h.targetValue : 1;
      const ratio = Math.min(1, Math.max(0, todayValue / safeTarget));
      const completed = ratio >= 1;
      const currentStreak = StreakEngine.computeCurrentStreak(h, todayKey, recordMap);
      const bestStreak = Math.max(currentStreak, StreakEngine.computeBestStreak(h, records));
      const totalCompletedDays = StreakEngine.countTotalCompletedDays(h, records);
      list.push({
        habit: h,
        todayValue,
        ratio,
        completed,
        currentStreak,
        bestStreak,
        totalCompletedDays
      });
    }
    return list;
  }

  static computeDailySummary(
    habits: Habit[],
    records: HabitRecord[],
    todayKey: string
  ): DailySummary {
    const activeHabits = habits.filter((h: Habit) => !h.archived);
    const totalHabits = activeHabits.length;
    const recordMap = StreakEngine.buildRecordMap(records);

    let completedHabits = 0;
    for (let i = 0; i < activeHabits.length; i++) {
      if (StreakEngine.isHabitCompletedOn(activeHabits[i], todayKey, recordMap)) {
        completedHabits++;
      }
    }
    const ratio = totalHabits > 0 ? completedHabits / totalHabits : 0;

    // Active global streak: consecutive days with at least 1 completed habit
    let activeStreakDays = 0;
    let cursor = todayKey;
    const hasAnyOn = (dk: string): boolean => {
      for (let j = 0; j < activeHabits.length; j++) {
        if (StreakEngine.isHabitCompletedOn(activeHabits[j], dk, recordMap)) {
          return true;
        }
      }
      return false;
    };
    if (!hasAnyOn(cursor)) {
      cursor = shiftDateKey(todayKey, -1);
    }
    for (let guard = 0; guard < 365; guard++) {
      if (hasAnyOn(cursor)) {
        activeStreakDays++;
        cursor = shiftDateKey(cursor, -1);
      } else {
        break;
      }
    }

    return {
      dateKey: todayKey,
      totalHabits,
      completedHabits,
      ratio,
      activeStreakDays
    };
  }

  static ratioToHeatmapLevel(ratio: number): number {
    if (ratio <= 0) {
      return 0;
    }
    if (ratio < 0.34) {
      return 1;
    }
    if (ratio < 0.67) {
      return 2;
    }
    if (ratio < 0.99) {
      return 3;
    }
    return 4;
  }

  static computeGlobalInsights(
    habits: Habit[],
    records: HabitRecord[],
    todayKey: string
  ): GlobalInsights {
    const activeHabits = habits.filter((h: Habit) => !h.archived);
    const totalCount = activeHabits.length;
    const recordMap = StreakEngine.buildRecordMap(records);

    let bestStreakAcrossAll = 0;
    let totalCheckIns = 0;
    for (let i = 0; i < activeHabits.length; i++) {
      const h = activeHabits[i];
      const best = StreakEngine.computeBestStreak(h, records);
      if (best > bestStreakAcrossAll) {
        bestStreakAcrossAll = best;
      }
      totalCheckIns += StreakEngine.countTotalCompletedDays(h, records);
    }

    // 90-day heatmap (13 weeks x 7 = 91 cells for clean grid)
    const keys91 = getPastDateKeys(todayKey, 91);
    const heatmap90: HeatmapCell[] = [];
    for (let i = 0; i < keys91.length; i++) {
      const dk = keys91[i];
      let done = 0;
      for (let j = 0; j < activeHabits.length; j++) {
        if (StreakEngine.isHabitCompletedOn(activeHabits[j], dk, recordMap)) {
          done++;
        }
      }
      const ratio = totalCount > 0 ? done / totalCount : 0;
      heatmap90.push({
        dateKey: dk,
        ratio,
        completedCount: done,
        totalCount,
        level: StreakEngine.ratioToHeatmapLevel(ratio)
      });
    }

    // Perfect days in last 30 days
    let perfectDaysLast30 = 0;
    const start30 = Math.max(0, heatmap90.length - 30);
    for (let i = start30; i < heatmap90.length; i++) {
      if (heatmap90[i].totalCount > 0 && heatmap90[i].completedCount >= heatmap90[i].totalCount) {
        perfectDaysLast30++;
      }
    }

    // 7-day rhythm wave
    const keys7 = getPastDateKeys(todayKey, 7);
    const rhythm7: DayRhythmPoint[] = [];
    let weekSum = 0;
    for (let i = 0; i < keys7.length; i++) {
      const dk = keys7[i];
      let done = 0;
      for (let j = 0; j < activeHabits.length; j++) {
        if (StreakEngine.isHabitCompletedOn(activeHabits[j], dk, recordMap)) {
          done++;
        }
      }
      const ratio = totalCount > 0 ? done / totalCount : 0;
      weekSum += ratio;
      rhythm7.push({
        dateKey: dk,
        weekdayLabel: getWeekdayShort(dk),
        ratio,
        completedCount: done,
        totalCount
      });
    }
    const weeklyAverageRate = keys7.length > 0 ? Math.round((weekSum / keys7.length) * 100) : 0;

    return {
      bestStreakAcrossAll,
      totalCheckIns,
      weeklyAverageRate,
      perfectDaysLast30,
      heatmap90,
      rhythm7
    };
  }
}
