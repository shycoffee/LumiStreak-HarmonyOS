import {
  DailySummary,
  GlobalInsights,
  Habit,
  HabitProgressView,
  ThemePreference
} from '../model/HabitModels';
import { HabitRepository } from '../data/HabitRepository';
import { DesignTokens, ThemePalette } from '../theme/DesignTokens';
import { getTodayKey } from '../utils/DateUtils';
import { StreakEngine } from '../utils/StreakEngine';
import { TodayView } from './TodayView';
import { InsightsView } from './InsightsView';
import { StudioView } from './StudioView';
import { HabitEditorSheet } from '../components/HabitEditorSheet';
import { FocusTimerSheet } from '../components/FocusTimerSheet';

interface NavTabItem {
  index: number;
  icon: string;
  label: string;
}

const NAV_TABS: NavTabItem[] = [
  { index: 0, icon: '◎', label: '今日光环' },
  { index: 1, icon: '◈', label: '节律洞察' },
  { index: 2, icon: '✦', label: '灵感空间' }
];

@Entry
@Component
struct Index {
  @StorageProp('systemIsDark') systemIsDark: boolean = false;

  @State private activeTab: number = 0;
  @State private themePref: ThemePreference = 'system';
  @State private refreshTick: number = 0;

  @State private progressItems: HabitProgressView[] = [];
  @State private summary: DailySummary = {
    dateKey: getTodayKey(),
    totalHabits: 0,
    completedHabits: 0,
    ratio: 0,
    activeStreakDays: 0
  };
  @State private insights: GlobalInsights = {
    bestStreakAcrossAll: 0,
    totalCheckIns: 0,
    weeklyAverageRate: 0,
    perfectDaysLast30: 0,
    heatmap90: [],
    rhythm7: []
  };

  // Modal sheet states
  @State private showEditor: boolean = false;
  @State private editingHabit: Habit | null = null;
  @State private timerHabit: Habit | null = null;

  aboutToAppear(): void {
    const repo = HabitRepository.getInstance();
    this.themePref = repo.getThemePreference();
    this.recomputeState();
  }

  private resolveIsDark(): boolean {
    if (this.themePref === 'dark') {
      return true;
    }
    if (this.themePref === 'light') {
      return false;
    }
    return this.systemIsDark;
  }

  private palette(): ThemePalette {
    return DesignTokens.getPalette(this.resolveIsDark());
  }

  private recomputeState(): void {
    const repo = HabitRepository.getInstance();
    const habits = repo.getHabits();
    const records = repo.getRecords();
    const todayKey = getTodayKey();

    this.progressItems = StreakEngine.buildHabitProgressList(habits, records, todayKey);
    this.summary = StreakEngine.computeDailySummary(habits, records, todayKey);
    this.insights = StreakEngine.computeGlobalInsights(habits, records, todayKey);
    this.refreshTick += 1;
  }

  private showToast(msg: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: msg, duration: 1800 });
    } catch (_e) {
      // Ignore toast errors in previewer environments
    }
  }

  private async handleTapProgress(item: HabitProgressView): Promise<void> {
    const repo = HabitRepository.getInstance();
    const updated = await repo.tapProgress(item.habit, getTodayKey());
    this.recomputeState();
    if (updated.completed) {
      this.showToast(`✨「${item.habit.title}」今日光环已点亮！`);
    }
  }

  private async handleSaveHabit(habit: Habit, isNew: boolean): Promise<void> {
    const repo = HabitRepository.getInstance();
    if (isNew) {
      await repo.addHabit(habit);
      this.showToast(`已创建习惯「${habit.title}」`);
    } else {
      await repo.updateHabit(habit);
      this.showToast(`已更新习惯「${habit.title}」`);
    }
    this.showEditor = false;
    this.editingHabit = null;
    this.recomputeState();
  }

  private async handleDeleteHabit(habitId: string): Promise<void> {
    const repo = HabitRepository.getInstance();
    await repo.deleteHabit(habitId);
    this.showEditor = false;
    this.editingHabit = null;
    this.recomputeState();
    this.showToast('已移除该习惯光环');
  }

  private async handleTimerComplete(minutes: number): Promise<void> {
    if (!this.timerHabit) {
      return;
    }
    const targetHabit = this.timerHabit;
    const repo = HabitRepository.getInstance();
    await repo.addTimerMinutes(targetHabit, getTodayKey(), minutes);
    this.timerHabit = null;
    this.recomputeState();
    this.showToast(`🎉 已记录「${targetHabit.title}」专注 ${minutes} 分钟`);
  }

  private async handleChangeTheme(pref: ThemePreference): Promise<void> {
    this.themePref = pref;
    await HabitRepository.getInstance().setThemePreference(pref);
    this.refreshTick += 1;
  }

  private async handleResetDemo(): Promise<void> {
    await HabitRepository.getInstance().resetDemoData();
    this.recomputeState();
    this.showToast('已恢复初始示例光环数据');
  }

  private handleExportSummary(): void {
    const text = HabitRepository.getInstance().exportSummaryText();
    const lineCount = text.split('\n').length;
    this.showToast(`已生成本地数据快照（共 ${lineCount} 行）`);
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // Main Content Area
      Column() {
        if (this.activeTab === 0) {
          TodayView({
            summary: this.summary,
            items: this.progressItems,
            isDark: this.resolveIsDark(),
            refreshTick: this.refreshTick,
            onTapProgress: (it: HabitProgressView) => {
              this.handleTapProgress(it);
            },
            onOpenTimer: (it: HabitProgressView) => {
              this.timerHabit = it.habit;
            },
            onEditHabit: (it: HabitProgressView) => {
              this.editingHabit = it.habit;
              this.showEditor = true;
            },
            onCreateHabit: () => {
              this.editingHabit = null;
              this.showEditor = true;
            }
          })
        } else if (this.activeTab === 1) {
          InsightsView({
            insights: this.insights,
            items: this.progressItems,
            isDark: this.resolveIsDark(),
            refreshTick: this.refreshTick
          })
        } else {
          StudioView({
            summary: this.summary,
            items: this.progressItems,
            themePref: this.themePref,
            isDark: this.resolveIsDark(),
            onChangeTheme: (pref: ThemePreference) => {
              this.handleChangeTheme(pref);
            },
            onResetDemo: () => {
              this.handleResetDemo();
            },
            onExportSummary: () => {
              this.handleExportSummary();
            }
          })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.palette().pageBg)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

      // Signature Floating Glass Pill Navigation Bar
      Row({ space: 6 }) {
        ForEach(NAV_TABS, (tab: NavTabItem) => {
          Row({ space: 6 }) {
            Text(tab.icon)
              .fontSize(16)
              .fontColor(this.activeTab === tab.index
                ? '#FFFFFF'
                : this.palette().textSecondary)

            if (this.activeTab === tab.index) {
              Text(tab.label)
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
          }
          .padding({
            left: this.activeTab === tab.index ? 18 : 16,
            right: this.activeTab === tab.index ? 18 : 16,
            top: 10,
            bottom: 10
          })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .backgroundColor(this.activeTab === tab.index
            ? this.palette().brandPrimary
            : Color.Transparent)
          .onClick(() => {
            this.activeTab = tab.index;
            this.refreshTick += 1;
          })
        }, (tab: NavTabItem) => `${tab.index}`)
      }
      .padding(6)
      .margin({ bottom: 18 })
      .borderRadius(DesignTokens.RADIUS_PILL)
      .backgroundColor(this.palette().glassBg)
      .border({ width: 1, color: this.palette().cardBorder })
      .shadow({
        radius: 24,
        color: this.palette().shadowColor,
        offsetX: 0,
        offsetY: 8
      })

      // Half-Sheet Modal Overlay: Habit Creator / Editor
      if (this.showEditor) {
        Stack({ alignContent: Alignment.Bottom }) {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#7A000000')
            .onClick(() => {
              this.showEditor = false;
              this.editingHabit = null;
            })

          HabitEditorSheet({
            editingHabit: this.editingHabit,
            isDark: this.resolveIsDark(),
            onSave: (habit: Habit, isNew: boolean) => {
              this.handleSaveHabit(habit, isNew);
            },
            onDelete: (habitId: string) => {
              this.handleDeleteHabit(habitId);
            },
            onClose: () => {
              this.showEditor = false;
              this.editingHabit = null;
            }
          })
        }
        .width('100%')
        .height('100%')
      }

      // Half-Sheet Modal Overlay: Orbital Focus Timer
      if (this.timerHabit !== null) {
        Stack({ alignContent: Alignment.Bottom }) {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#7A000000')
            .onClick(() => {
              this.timerHabit = null;
            })

          FocusTimerSheet({
            habit: this.timerHabit,
            isDark: this.resolveIsDark(),
            onCompleteMinutes: (mins: number) => {
              this.handleTimerComplete(mins);
            },
            onClose: () => {
              this.timerHabit = null;
            }
          })
        }
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
  }
}
