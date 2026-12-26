import { DailySummary, HabitProgressView } from '../model/HabitModels';
import { DesignTokens, ThemePalette } from '../theme/DesignTokens';

/**
 * 「鸿蒙万能卡片预览 · ServiceCardPreview」
 *
 * Live preview of LumiStreak's HarmonyOS NEXT 2x2 and 2x4 Service Widgets,
 * showcasing card-first glancing ergonomics with live user habit progress.
 */
@Component
export struct ServiceCardPreview {
  @Prop summary: DailySummary;
  @Prop items: HabitProgressView[];
  @Prop isDark: boolean;

  build() {
    Column({ space: 14 }) {
      Row() {
        Column({ space: 2 }) {
          Text('鸿蒙万能服务卡片')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)
          Text('实时同步今日光环 · 支持桌面 2×2 / 2×4 布局')
            .fontSize(12)
            .fontColor(this.palette().textTertiary)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
      }
      .width('100%')

      // 2x4 Wide HarmonyOS Service Card Preview
      Row({ space: 14 }) {
        Column({ space: 4 }) {
          Text('鸿光习惯')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor('#93C5FD')
          Text(`${Math.round(this.summary.ratio * 100)}%`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text(`${this.summary.completedHabits}/${this.summary.totalHabits} 今日点亮`)
            .fontSize(11)
            .fontColor('#CBD5E1')
          Text(`🔥 连续 ${this.summary.activeStreakDays} 天`)
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FBBF24')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .width(104)

        Column({ space: 6 }) {
          ForEach(this.items.slice(0, 3), (it: HabitProgressView) => {
            Row({ space: 8 }) {
              Text(it.habit.glyph).fontSize(14)
              Text(it.habit.title)
                .fontSize(12)
                .fontColor('#F8FAFC')
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(it.completed ? '●' : '○')
                .fontSize(12)
                .fontColor(it.completed
                  ? DesignTokens.getMineralTone(it.habit.toneId).glow
                  : '#64748B')
            }
            .width('100%')
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .borderRadius(12)
            .backgroundColor('#1AFFFFFF')
          }, (it: HabitProgressView) => it.habit.id)
        }
        .layoutWeight(1)
      }
      .width('100%')
      .padding(16)
      .borderRadius(22)
      .linearGradient({
        angle: 135,
        colors: [['#0F172A', 0.0], ['#172554', 0.55], ['#0F3D4C', 1.0]]
      })
      .shadow({
        radius: 16,
        color: '#2A0F172A',
        offsetX: 0,
        offsetY: 6
      })
    }
    .width('100%')
    .padding(18)
    .borderRadius(DesignTokens.RADIUS_CARD)
    .backgroundColor(this.palette().cardBg)
    .border({ width: 1, color: this.palette().cardBorder })
  }

  private palette(): ThemePalette {
    return DesignTokens.getPalette(this.isDark);
  }
}
