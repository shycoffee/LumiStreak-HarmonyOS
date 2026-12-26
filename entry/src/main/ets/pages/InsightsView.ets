import { GlobalInsights, HabitProgressView } from '../model/HabitModels';
import { DesignTokens, ThemePalette } from '../theme/DesignTokens';
import { HeatmapCanvas } from '../components/HeatmapCanvas';
import { RhythmWaveChart } from '../components/RhythmWaveChart';

@Component
export struct InsightsView {
  @Prop insights: GlobalInsights;
  @Prop items: HabitProgressView[];
  @Prop isDark: boolean;
  @Prop refreshTick: number;

  @Builder
  private KpiCard(title: string, value: string, unit: string, accent: string) {
    Column({ space: 6 }) {
      Text(title)
        .fontSize(12)
        .fontColor(this.palette().textSecondary)

      Row({ space: 4 }) {
        Text(value)
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(accent)
        Text(unit)
          .fontSize(12)
          .fontColor(this.palette().textTertiary)
          .margin({ bottom: 4 })
      }
      .alignItems(VerticalAlign.Bottom)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .borderRadius(DesignTokens.RADIUS_SUBCARD)
    .backgroundColor(this.palette().cardBg)
    .border({ width: 1, color: this.palette().cardBorder })
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        // Header
        Column({ space: 2 }) {
          Text('节律洞察')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)
          Text('看见时间沉淀下的复利轨迹')
            .fontSize(13)
            .fontColor(this.palette().textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        // 2x2 Bento KPI Grid
        GridRow({
          columns: { sm: 2, md: 4 },
          gutter: { x: 12, y: 12 }
        }) {
          GridCol() {
            this.KpiCard('历史最长连击', `${this.insights.bestStreakAcrossAll}`, '天', '#D97706')
          }
          GridCol() {
            this.KpiCard('累计点亮次数', `${this.insights.totalCheckIns}`, '次', this.palette().brandPrimary)
          }
          GridCol() {
            this.KpiCard('近 7 日达成率', `${this.insights.weeklyAverageRate}`, '%', this.palette().success)
          }
          GridCol() {
            this.KpiCard('30 日圆满天数', `${this.insights.perfectDaysLast30}`, '天', '#7C3AED')
          }
        }
        .width('100%')

        // 90-day Luminous Heatmap
        HeatmapCanvas({
          cells: this.insights.heatmap90,
          isDark: this.isDark,
          refreshTick: this.refreshTick
        })

        // 7-day Rhythm Wave Chart
        RhythmWaveChart({
          points: this.insights.rhythm7,
          isDark: this.isDark,
          refreshTick: this.refreshTick
        })

        // Per-Habit Streak Ranking
        Column({ space: 12 }) {
          Text('各习惯光环排行')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)

          ForEach(this.items, (it: HabitProgressView) => {
            Row({ space: 12 }) {
              Stack({ alignContent: Alignment.Center }) {
                Text(it.habit.glyph).fontSize(18)
              }
              .width(38)
              .height(38)
              .borderRadius(19)
              .backgroundColor(DesignTokens.getSoftToneBg(it.habit.toneId, this.isDark))

              Column({ space: 5 }) {
                Row() {
                  Text(it.habit.title)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.palette().textPrimary)
                  Blank()
                  Text(`当前 ${it.currentStreak} 天 · 最佳 ${it.bestStreak} 天`)
                    .fontSize(11)
                    .fontColor(this.palette().textSecondary)
                }
                .width('100%')

                // Mineral Progress Bar
                Stack({ alignContent: Alignment.Start }) {
                  Row()
                    .width('100%')
                    .height(6)
                    .borderRadius(3)
                    .backgroundColor(this.palette().ringTrack)

                  Row()
                    .width(`${Math.min(100, Math.max(8, Math.round((it.totalCompletedDays / 21) * 100)))}%`)
                    .height(6)
                    .borderRadius(3)
                    .linearGradient({
                      angle: 90,
                      colors: [
                        [DesignTokens.getMineralTone(it.habit.toneId).glow, 0.0],
                        [DesignTokens.getMineralTone(it.habit.toneId).primary, 1.0]
                      ]
                    })
                }
                .width('100%')
              }
              .layoutWeight(1)
            }
            .width('100%')
          }, (it: HabitProgressView) => it.habit.id)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(18)
        .borderRadius(DesignTokens.RADIUS_CARD)
        .backgroundColor(this.palette().cardBg)
        .border({ width: 1, color: this.palette().cardBorder })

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
