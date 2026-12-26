import { curves } from '@kit.ArkUI';
import { HabitProgressView, getTimeSlotLabel } from '../model/HabitModels';
import { DesignTokens, MineralTone, ThemePalette } from '../theme/DesignTokens';

/**
 * 「光环习惯卡片 · HabitHaloCard」
 *
 * Tactile HarmonyOS card featuring:
 * - Custom Canvas orbital progress ring with Oriental Mineral accent gradient
 * - Fluid spring micro-interaction on tap
 * - Dedicated Focus Timer pill trigger for timed habits
 */
@Component
export struct HabitHaloCard {
  @Prop item: HabitProgressView;
  @Prop isDark: boolean;
  @Prop @Watch('onItemChanged') refreshTick: number = 0;

  onTapProgress: (item: HabitProgressView) => void = () => {};
  onOpenTimer: (item: HabitProgressView) => void = () => {};
  onEditHabit: (item: HabitProgressView) => void = () => {};

  @State private pressScale: number = 1.0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasReady: boolean = false;

  onItemChanged(): void {
    if (this.canvasReady) {
      this.drawRing();
    }
  }

  private drawRing(): void {
    const w = this.ctx.width;
    const h = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);

    const cx = w / 2;
    const cy = h / 2;
    const radius = Math.min(w, h) * 0.41;
    const strokeW = 5.5;
    const tone: MineralTone = DesignTokens.getMineralTone(this.item.habit.toneId);
    const ratio = Math.min(1, Math.max(0, this.item.ratio));

    // Ambient halo when completed
    if (this.item.completed) {
      const glow = this.ctx.createRadialGradient(cx, cy, radius * 0.35, cx, cy, radius * 1.18);
      glow.addColorStop(0, `${tone.glow}38`);
      glow.addColorStop(1, `${tone.glow}00`);
      this.ctx.fillStyle = glow;
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, radius * 1.18, 0, Math.PI * 2);
      this.ctx.fill();
    }

    // Track ring
    this.ctx.strokeStyle = this.isDark ? 'rgba(255,255,255,0.10)' : 'rgba(22,26,38,0.08)';
    this.ctx.lineWidth = strokeW;
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, radius, 0, Math.PI * 2);
    this.ctx.stroke();

    // Active progress arc
    if (ratio > 0.005) {
      const start = -Math.PI / 2;
      const end = start + Math.PI * 2 * ratio;
      const grad = this.ctx.createLinearGradient(cx - radius, cy - radius, cx + radius, cy + radius);
      grad.addColorStop(0, tone.glow);
      grad.addColorStop(1, tone.primary);

      this.ctx.strokeStyle = grad;
      this.ctx.lineWidth = strokeW;
      this.ctx.lineCap = 'round';
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, radius, start, end);
      this.ctx.stroke();
    }
  }

  private triggerTap(): void {
    this.getUIContext().animateTo({ curve: curves.springMotion(0.32, 0.72) }, () => {
      this.pressScale = 0.95;
    });
    setTimeout(() => {
      this.getUIContext().animateTo({ curve: curves.springMotion(0.32, 0.72) }, () => {
        this.pressScale = 1.0;
      });
    }, 110);
    this.onTapProgress(this.item);
  }

  private getProgressText(): string {
    const h = this.item.habit;
    if (h.kind === 'check') {
      return this.item.completed ? '已点亮' : '待打卡';
    }
    return `${this.item.todayValue}/${h.targetValue} ${h.unit}`;
  }

  build() {
    Column({ space: 10 }) {
      // Top row: Streak pill + Edit button
      Row() {
        Row({ space: 3 }) {
          Text(this.item.currentStreak > 0 ? '🔥' : '◌')
            .fontSize(11)
          Text(this.item.currentStreak > 0 ? `${this.item.currentStreak}天` : '新星')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.item.currentStreak > 0
              ? DesignTokens.getMineralTone(this.item.habit.toneId).primary
              : this.palette().textTertiary)
        }
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .borderRadius(DesignTokens.RADIUS_PILL)
        .backgroundColor(DesignTokens.getSoftToneBg(this.item.habit.toneId, this.isDark))

        Blank()

        Text('···')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.palette().textTertiary)
          .padding({ left: 6, right: 4, top: 2, bottom: 2 })
          .onClick(() => {
            this.onEditHabit(this.item);
          })
      }
      .width('100%')

      // Center: Luminous Orbital Ring + Glyph
      Stack({ alignContent: Alignment.Center }) {
        Canvas(this.ctx)
          .width(74)
          .height(74)
          .onReady(() => {
            this.canvasReady = true;
            this.drawRing();
          })

        Stack({ alignContent: Alignment.Center }) {
          Text(this.item.habit.glyph)
            .fontSize(26)
        }
        .width(50)
        .height(50)
        .borderRadius(25)
        .backgroundColor(this.item.completed
          ? DesignTokens.getSoftToneBg(this.item.habit.toneId, this.isDark)
          : this.palette().pillBg)
      }
      .width(74)
      .height(74)

      // Title & subtitle
      Column({ space: 2 }) {
        Text(this.item.habit.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.palette().textPrimary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(getTimeSlotLabel(this.item.habit.timeSlot))
          .fontSize(11)
          .fontColor(this.palette().textTertiary)
      }
      .alignItems(HorizontalAlign.Center)

      // Footer: Progress pill or Focus Timer trigger
      Row({ space: 6 }) {
        Text(this.getProgressText())
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.item.completed
            ? '#FFFFFF'
            : this.palette().textSecondary)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .backgroundColor(this.item.completed
            ? DesignTokens.getMineralTone(this.item.habit.toneId).primary
            : this.palette().pillBg)

        if (this.item.habit.kind === 'timer' && !this.item.completed) {
          Text('专注')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(DesignTokens.getMineralTone(this.item.habit.toneId).primary)
            .padding({ left: 9, right: 9, top: 5, bottom: 5 })
            .borderRadius(DesignTokens.RADIUS_PILL)
            .backgroundColor(DesignTokens.getSoftToneBg(this.item.habit.toneId, this.isDark))
            .onClick(() => {
              this.onOpenTimer(this.item);
            })
        }
      }
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 12, bottom: 14 })
    .borderRadius(DesignTokens.RADIUS_CARD)
    .backgroundColor(this.palette().cardBg)
    .border({
      width: this.item.completed ? 1.5 : 1,
      color: this.item.completed
        ? `${DesignTokens.getMineralTone(this.item.habit.toneId).glow}66`
        : this.palette().cardBorder
    })
    .shadow({
      radius: this.item.completed ? 18 : 10,
      color: this.item.completed
        ? `${DesignTokens.getMineralTone(this.item.habit.toneId).primary}22`
        : this.palette().shadowColor,
      offsetX: 0,
      offsetY: 5
    })
    .scale({ x: this.pressScale, y: this.pressScale })
    .onClick(() => {
      this.triggerTap();
    })
  }

  private palette(): ThemePalette {
    return DesignTokens.getPalette(this.isDark);
  }
}
