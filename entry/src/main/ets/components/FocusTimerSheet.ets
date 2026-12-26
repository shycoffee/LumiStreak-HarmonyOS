import { Habit } from '../model/HabitModels';
import { DesignTokens, MineralTone, ThemePalette } from '../theme/DesignTokens';
import { formatTimerSeconds } from '../utils/DateUtils';

/**
 * 「光环专注计时器 · FocusTimerSheet」
 *
 * Immersive HarmonyOS sheet combining Streaks habit logging with Forest-style
 * orbital focus countdown for timed habits (meditation, reading, study).
 */
@Component
export struct FocusTimerSheet {
  @Prop habit: Habit;
  @Prop isDark: boolean;

  onCompleteMinutes: (minutes: number) => void = () => {};
  onClose: () => void = () => {};

  @State private totalSeconds: number = 600;
  @State private remainingSeconds: number = 600;
  @State private isRunning: boolean = false;
  @State private elapsedSeconds: number = 0;

  private timerId: number = -1;
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasReady: boolean = false;

  aboutToAppear(): void {
    const mins = Math.max(1, this.habit.targetValue);
    this.totalSeconds = mins * 60;
    this.remainingSeconds = this.totalSeconds;
    this.elapsedSeconds = 0;
  }

  aboutToDisappear(): void {
    this.stopInterval();
  }

  private stopInterval(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
    this.isRunning = false;
  }

  private toggleTimer(): void {
    if (this.isRunning) {
      this.stopInterval();
      return;
    }
    if (this.remainingSeconds <= 0) {
      this.remainingSeconds = this.totalSeconds;
      this.elapsedSeconds = 0;
    }
    this.isRunning = true;
    this.timerId = setInterval(() => {
      if (this.remainingSeconds > 1) {
        this.remainingSeconds -= 1;
        this.elapsedSeconds += 1;
        this.drawTimerRing();
      } else {
        this.remainingSeconds = 0;
        this.elapsedSeconds += 1;
        this.stopInterval();
        this.drawTimerRing();
        const completedMins = Math.max(1, Math.round(this.totalSeconds / 60));
        this.onCompleteMinutes(completedMins);
      }
    }, 1000);
  }

  private adjustMinutes(deltaMins: number): void {
    if (this.isRunning) {
      return;
    }
    const nextMins = Math.max(1, Math.min(90, Math.round(this.totalSeconds / 60) + deltaMins));
    this.totalSeconds = nextMins * 60;
    this.remainingSeconds = this.totalSeconds;
    this.elapsedSeconds = 0;
    this.drawTimerRing();
  }

  private finishNow(): void {
    this.stopInterval();
    const loggedMins = this.elapsedSeconds >= 60
      ? Math.max(1, Math.round(this.elapsedSeconds / 60))
      : Math.max(1, Math.round(this.totalSeconds / 60));
    this.onCompleteMinutes(loggedMins);
  }

  private drawTimerRing(): void {
    if (!this.canvasReady) {
      return;
    }
    const w = this.ctx.width;
    const h = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);

    const cx = w / 2;
    const cy = h / 2;
    const radius = Math.min(w, h) * 0.42;
    const tone: MineralTone = DesignTokens.getMineralTone(this.habit.toneId);
    const progress = this.totalSeconds > 0
      ? Math.min(1, Math.max(0, (this.totalSeconds - this.remainingSeconds) / this.totalSeconds))
      : 0;

    // Ambient breathing halo
    const glow = this.ctx.createRadialGradient(cx, cy, radius * 0.3, cx, cy, radius * 1.18);
    glow.addColorStop(0, `${tone.glow}2E`);
    glow.addColorStop(1, `${tone.glow}00`);
    this.ctx.fillStyle = glow;
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, radius * 1.18, 0, Math.PI * 2);
    this.ctx.fill();

    // Base track
    this.ctx.strokeStyle = this.isDark ? 'rgba(255,255,255,0.10)' : 'rgba(22,26,38,0.08)';
    this.ctx.lineWidth = 10;
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, radius, 0, Math.PI * 2);
    this.ctx.stroke();

    // Active sweep arc
    const start = -Math.PI / 2;
    const end = start + Math.PI * 2 * Math.max(0.02, progress);
    const grad = this.ctx.createLinearGradient(cx - radius, cy - radius, cx + radius, cy + radius);
    grad.addColorStop(0, tone.glow);
    grad.addColorStop(1, tone.primary);
    this.ctx.strokeStyle = grad;
    this.ctx.lineWidth = 10;
    this.ctx.lineCap = 'round';
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, radius, start, end);
    this.ctx.stroke();
  }

  build() {
    Column({ space: 18 }) {
      // Handle bar
      Row()
        .width(40)
        .height(4)
        .borderRadius(2)
        .backgroundColor(this.palette().divider)

      // Header
      Row() {
        Row({ space: 10 }) {
          Text(this.habit.glyph)
            .fontSize(26)
          Column({ space: 2 }) {
            Text(this.habit.title)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.palette().textPrimary)
            Text('光环专注模式 · 沉浸当下')
              .fontSize(12)
              .fontColor(this.palette().textTertiary)
          }
          .alignItems(HorizontalAlign.Start)
        }

        Blank()

        Text('关闭')
          .fontSize(14)
          .fontColor(this.palette().textSecondary)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .backgroundColor(this.palette().pillBg)
          .onClick(() => {
            this.stopInterval();
            this.onClose();
          })
      }
      .width('100%')

      // Orbital Timer Ring
      Stack({ alignContent: Alignment.Center }) {
        Canvas(this.ctx)
          .width(220)
          .height(220)
          .onReady(() => {
            this.canvasReady = true;
            this.drawTimerRing();
          })

        Column({ space: 4 }) {
          Text(formatTimerSeconds(this.remainingSeconds))
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)
          Text(this.isRunning ? '正在积蓄光环能量...' : '准备就绪')
            .fontSize(12)
            .fontColor(this.palette().textSecondary)
        }
      }
      .width(220)
      .height(220)

      // Quick duration adjusters (when paused)
      Row({ space: 12 }) {
        Text('-5 分钟')
          .fontSize(13)
          .fontColor(this.isRunning ? this.palette().textTertiary : this.palette().textPrimary)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .backgroundColor(this.palette().pillBg)
          .onClick(() => this.adjustMinutes(-5))

        Text(`${Math.round(this.totalSeconds / 60)} 分钟目标`)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.palette().textSecondary)

        Text('+5 分钟')
          .fontSize(13)
          .fontColor(this.isRunning ? this.palette().textTertiary : this.palette().textPrimary)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .borderRadius(DesignTokens.RADIUS_PILL)
          .backgroundColor(this.palette().pillBg)
          .onClick(() => this.adjustMinutes(5))
      }
      .alignItems(VerticalAlign.Center)

      // Action buttons
      Row({ space: 12 }) {
        Button(this.isRunning ? '暂停专注' : '开始专注')
          .layoutWeight(1)
          .height(48)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .backgroundColor(DesignTokens.getMineralTone(this.habit.toneId).primary)
          .borderRadius(DesignTokens.RADIUS_PILL)
          .onClick(() => this.toggleTimer())

        Button('直接打卡完成')
          .height(48)
          .padding({ left: 18, right: 18 })
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.palette().textPrimary)
          .backgroundColor(this.palette().pillBg)
          .borderRadius(DesignTokens.RADIUS_PILL)
          .onClick(() => this.finishNow())
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 14, bottom: 28 })
    .borderRadius({ topLeft: 28, topRight: 28 })
    .backgroundColor(this.palette().cardBgElevated)
  }

  private palette(): ThemePalette {
    return DesignTokens.getPalette(this.isDark);
  }
}
