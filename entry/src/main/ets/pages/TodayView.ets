import {
  DailySummary,
  HabitProgressView,
  TIME_SLOT_FILTERS,
  TimeSlotOption
} from '../model/HabitModels';
import { DesignTokens, ThemePalette } from '../theme/DesignTokens';
import { SolarHaloDashboard } from '../components/SolarHaloDashboard';
import { HabitHaloCard } from '../components/HabitHaloCard';

@Component
export struct TodayView {
  @Prop summary: DailySummary;
  @Prop items: HabitProgressView[];
  @Prop isDark: boolean;
  @Prop refreshTick: number;

  onTapProgress: (item: HabitProgressView) => void = () => {};
  onOpenTimer: (item: HabitProgressView) => void = () => {};
  onEditHabit: (item: HabitProgressView) => void = () => {};
  onCreateHabit: () => void = () => {};

  @State private selectedFilter: string = 'all';

  private getFilteredItems(): HabitProgressView[] {
    if (this.selectedFilter === 'all') {
      return this.items;
    }
    if (this.selectedFilter === 'done') {
      return this.items.filter((it: HabitProgressView) => it.completed);
    }
    return this.items.filter((it: HabitProgressView) => it.habit.timeSlot === this.selectedFilter);
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        // Brand Header Row
        Row() {
          Row({ space: 8 }) {
            Stack({ alignContent: Alignment.Center }) {
              Text('✦')
                .fontSize(14)
                .fontColor('#FFFFFF')
            }
            .width(30)
            .height(30)
            .borderRadius(15)
            .linearGradient({
              angle: 135,
              colors: [['#38BDF8', 0.0], ['#0A59F7', 1.0]]
            })

            Column({ space: 1 }) {
              Text('鸿光习惯')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.palette().textPrimary)
              Text('LumiStreak · 东方光韵')
                .fontSize(10)
                .fontColor(this.palette().textTertiary)
                .letterSpacing(0.8)
            }
            .alignItems(HorizontalAlign.Start)
          }

          Blank()

          Row({ space: 4 }) {
            Text('＋')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Text('新光环')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
          }
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .linearGradient({
            angle: 135,
            colors: [['#38BDF8', 0.0], ['#0A59F7', 1.0]]
          })
          .shadow({
            radius: 12,
            color: '#330A59F7',
            offsetX: 0,
            offsetY: 4
          })
          .onClick(() => this.onCreateHabit())
        }
        .width('100%')

        // Signature Solar Halo Dashboard
        SolarHaloDashboard({
          summary: this.summary,
          isDark: this.isDark,
          refreshTick: this.refreshTick
        })

        // Horizontal Time-Slot Filter Pills
        Scroll() {
          Row({ space: 8 }) {
            ForEach(TIME_SLOT_FILTERS, (opt: TimeSlotOption) => {
              Text(opt.label)
                .fontSize(13)
                .fontWeight(this.selectedFilter === opt.id ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.selectedFilter === opt.id
                  ? this.palette().textOnAccent
                  : this.palette().textSecondary)
                .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                .borderRadius(DesignTokens.RADIUS_PILL)
                .backgroundColor(this.selectedFilter === opt.id
                  ? this.palette().pillActiveBg
                  : this.palette().pillBg)
                .onClick(() => {
                  this.selectedFilter = opt.id;
                })
            }, (opt: TimeSlotOption) => opt.id)
          }
        }
        .width('100%')
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)

        // Responsive Multi-Device Habit Halo Grid (Phone: 2 cols, Tablet: 3-4 cols)
        if (this.getFilteredItems().length === 0) {
          Column({ space: 10 }) {
            Text('✨')
              .fontSize(34)
            Text('当前筛选下暂无习惯光环')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().textSecondary)
            Text('轻触右上角「＋ 新光环」或切换时段查看')
              .fontSize(12)
              .fontColor(this.palette().textTertiary)
          }
          .width('100%')
          .padding({ top: 44, bottom: 44 })
          .borderRadius(DesignTokens.RADIUS_CARD)
          .backgroundColor(this.palette().cardBg)
          .border({ width: 1, color: this.palette().cardBorder })
        } else {
          GridRow({
            columns: { sm: 2, md: 3, lg: 4 },
            gutter: { x: 12, y: 12 }
          }) {
            ForEach(this.getFilteredItems(), (item: HabitProgressView) => {
              GridCol() {
                HabitHaloCard({
                  item: item,
                  isDark: this.isDark,
                  refreshTick: this.refreshTick,
                  onTapProgress: (it: HabitProgressView) => this.onTapProgress(it),
                  onOpenTimer: (it: HabitProgressView) => this.onOpenTimer(it),
                  onEditHabit: (it: HabitProgressView) => this.onEditHabit(it)
                })
              }
            }, (item: HabitProgressView) => `${item.habit.id}_${item.todayValue}_${item.completed}`)
          }
          .width('100%')
        }

        // Bottom spacing for floating pill tab bar
        Row().height(84)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 16 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  private palette(): ThemePalette {
    return DesignTokens.getPalette(this.isDark);
  }
}
