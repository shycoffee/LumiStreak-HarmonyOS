import { DailySummary } from '../model/HabitModels';
import { DesignTokens, ThemePalette } from '../theme/DesignTokens';
import { getDisplayDateHeader, getTimeGreeting } from '../utils/DateUtils';

/**
 * 「日轨光晕仪表盘 · SolarHaloDashboard」
 *
 * Signature hero widget of the Luminous Orbital design language.
 * Renders a concentric HarmonyOS luminous progress halo with ambient radial glow
 * and a traveling orbital star node on an antialiased Canvas.
 */
@Component
export struct SolarHaloDashboard {
  @Prop summary: DailySummary;
  @Prop isDark: boolean;
  @Prop @Watch('onSummaryChanged') refreshTick: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasReady: boolean = false;

  onSummaryChanged(): void {
    if (this.canvasReady) {
      this.drawHalo();
    }
  }

  private drawHalo(): void {
    const w = this.ctx.width;
    const h = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);

    const cx = w / 2;
    const cy = h / 2;
    const radius = Math.min(w, h) * 0.39;
    const lineWidth = Math.max(8, Math.min(w, h) * 0.085);
    const ratio = Math.min(1, Math.max(0, this.summary.ratio));

    // Soft ambient radial glow behind ring
    const glowGrad = this.ctx.createRadialGradient(cx, cy, radius * 0.2, cx, cy, radius * 1.25);
    if (ratio >= 1) {
      glowGrad.addColorStop(0, this.isDark ? 'rgba(45, 212, 191, 0.24)' : 'rgba(13, 148, 136, 0.16)');
      glowGrad.addColorStop(0.65, this.isDark ? 'rgba(56, 189, 248, 0.10)' : 'rgba(10, 89, 247, 0.06)');
      glowGrad.addColorStop(1, 'rgba(0, 0, 0, 0)');
    } else {
      glowGrad.addColorStop(0, this.isDark ? 'rgba(56, 189, 248, 0.18)' : 'rgba(10, 89, 247, 0.12)');
      glowGrad.addColorStop(1, 'rgba(0, 0, 0, 0)');
    }
    this.ctx.fillStyle = glowGrad;
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, radius * 1.25, 0, Math.PI * 2);
    this.ctx.fill();

    // Subtle inner orbital guide ring
    this.ctx.strokeStyle = this.isDark ? 'rgba(255, 255, 255, 0.08)' : 'rgba(22, 26, 38, 0.07)';
    this.ctx.lineWidth = 1.2;
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, radius * 0.74, 0, Math.PI * 2);
    this.ctx.stroke();

    // Outer base track
    this.ctx.strokeStyle = this.isDark ? 'rgba(255, 255, 255, 0.10)' : 'rgba(22, 26, 38, 0.08)';
    this.ctx.lineWidth = lineWidth;
    this.ctx.lineCap = 'round';
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, radius, 0, Math.PI * 2);
    this.ctx.stroke();

    // Active luminous progress arc
    if (ratio > 0.005) {
      const startAngle = -Math.PI / 2;
      const endAngle = startAngle + Math.PI * 2 * ratio;

      const strokeGrad = this.ctx.createLinearGradient(cx - radius, cy - radius, cx + radius, cy + radius);
      strokeGrad.addColorStop(0, '#38BDF8');
      strokeGrad.addColorStop(0.55, '#2DD4BF');
      strokeGrad.addColorStop(1, ratio >= 1 ? '#FBBF24' : '#0A59F7');

      this.ctx.strokeStyle = strokeGrad;
      this.ctx.lineWidth = lineWidth;
      this.ctx.lineCap = 'round';
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, radius, startAngle, endAngle);
      this.ctx.stroke();

      // Glowing orbital tip node
      const tipX = cx + Math.cos(endAngle) * radius;
      const tipY = cy + Math.sin(endAngle) * radius;
      const tipGlow = this.ctx.createRadialGradient(tipX, tipY, 1, tipX, tipY, lineWidth * 1.3);
      tipGlow.addColorStop(0, 'rgba(255, 255, 255, 0.95)');
      tipGlow.addColorStop(0.45, 'rgba(251, 191, 36, 0.55)');
      tipGlow.addColorStop(1, 'rgba(251, 191, 36, 0)');
      this.ctx.fillStyle = tipGlow;
      this.ctx.beginPath();
      this.ctx.arc(tipX, tipY, lineWidth * 1.3, 0, Math.PI * 2);
      this.ctx.fill();

      this.ctx.fillStyle = '#FFFFFF';
      this.ctx.beginPath();
      this.ctx.arc(tipX, tipY, lineWidth * 0.36, 0, Math.PI * 2);
      this.ctx.fill();
    }
  }

  private getStatusLabel(): string {
    if (this.summary.totalHabits === 0) {
      return '添加你的第一个习惯光环';
    }
    if (this.summary.ratio >= 1) {
      return '今日星轨已圆满点亮 ✨';
    }
    if (this.summary.ratio >= 0.5) {
      return '节律正佳，即将完成全部目标';
    }
    return '轻触下方光环，开启微光打卡';
  }

  build() {
    Row({ space: 16 }) {
      // Left: Contextual Date, Greeting, Streak Badge
      Column({ space: 6 }) {
        Text(getDisplayDateHeader())
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.palette().textSecondary)
          .letterSpacing(0.6)

        Text(getTimeGreeting())
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.palette().textPrimary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(this.getStatusLabel())
          .fontSize(13)
          .fontColor(this.palette().textSecondary)
          .margin({ top: 2 })

        Row({ space: 8 }) {
          Row({ space: 4 }) {
            Text('🔥')
              .fontSize(12)
            Text(`连击 ${this.summary.activeStreakDays} 天`)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.isDark ? '#FBBF24' : '#B45309')
          }
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .backgroundColor(this.isDark ? '#2B2212' : '#FEF3C7')

          Row({ space: 4 }) {
            Text(`${this.summary.completedHabits}/${this.summary.totalHabits}`)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.palette().brandPrimary)
            Text('已点亮')
              .fontSize(12)
              .fontColor(this.palette().textSecondary)
          }
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .backgroundColor(this.palette().pillBg)
        }
        .margin({ top: 8 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // Right: Concentric Luminous Orbital Ring
      Stack({ alignContent: Alignment.Center }) {
        Canvas(this.ctx)
          .width(106)
          .height(106)
          .onReady(() => {
            this.canvasReady = true;
            this.drawHalo();
          })

        Column({ space: 1 }) {
          Text(`${Math.round(this.summary.ratio * 100)}%`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)
          Text('光环度')
            .fontSize(10)
            .fontColor(this.palette().textTertiary)
        }
      }
      .width(106)
      .height(106)
    }
    .width('100%')
    .padding({ left: 20, right: 16, top: 18, bottom: 18 })
    .borderRadius(DesignTokens.RADIUS_CARD)
    .linearGradient({
      angle: 135,
      colors: this.isDark
        ? [['#1A2540', 0.0], ['#131B2E', 0.58], ['#122736', 1.0]]
        : [['#FFFFFF', 0.0], ['#FBFBF7', 0.55], ['#EEF6FF', 1.0]]
    })
    .border({
      width: 1,
      color: this.palette().cardBorder
    })
    .shadow({
      radius: 22,
      color: this.palette().shadowColor,
      offsetX: 0,
      offsetY: 8
    })
  }

  private palette(): ThemePalette {
    return DesignTokens.getPalette(this.isDark);
  }
}
