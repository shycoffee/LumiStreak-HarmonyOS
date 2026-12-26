import { DayRhythmPoint } from '../model/HabitModels';
import { DesignTokens, ThemePalette } from '../theme/DesignTokens';

/**
 * 「周节律光波图 · RhythmWaveChart」
 *
 * Smooth 7-day completion wave rendered via HarmonyOS Canvas Bezier curves
 * with soft vertical luminous gradient fill and glowing node markers.
 */
@Component
export struct RhythmWaveChart {
  @Prop points: DayRhythmPoint[];
  @Prop isDark: boolean;
  @Prop @Watch('onPointsChanged') refreshTick: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onPointsChanged(): void {
    if (this.ready) {
      this.drawWave();
    }
  }

  private drawWave(): void {
    const w = this.ctx.width;
    const h = this.ctx.height;
    if (w <= 0 || h <= 0 || this.points.length === 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);

    const padX = 18;
    const padTop = 18;
    const padBottom = 14;
    const chartW = w - padX * 2;
    const chartH = h - padTop - padBottom;

    // Horizontal dashed guide lines (50% & 100%)
    this.ctx.strokeStyle = this.isDark ? 'rgba(255,255,255,0.08)' : 'rgba(22,26,38,0.06)';
    this.ctx.lineWidth = 1;
    for (let g = 0; g <= 2; g++) {
      const gy = padTop + (chartH * g) / 2;
      this.ctx.beginPath();
      this.ctx.moveTo(padX, gy);
      this.ctx.lineTo(w - padX, gy);
      this.ctx.stroke();
    }

    const xs: number[] = [];
    const ys: number[] = [];
    const count = this.points.length;
    for (let i = 0; i < count; i++) {
      const x = count > 1 ? padX + (chartW * i) / (count - 1) : w / 2;
      const ratio = Math.min(1, Math.max(0, this.points[i].ratio));
      const y = padTop + chartH * (1 - ratio);
      xs.push(x);
      ys.push(y);
    }

    // Area gradient fill under smooth curve
    const areaGrad = this.ctx.createLinearGradient(0, padTop, 0, h - padBottom);
    areaGrad.addColorStop(0, this.isDark ? 'rgba(56, 189, 248, 0.34)' : 'rgba(10, 89, 247, 0.22)');
    areaGrad.addColorStop(1, 'rgba(56, 189, 248, 0.0)');

    this.ctx.beginPath();
    this.ctx.moveTo(xs[0], h - padBottom);
    this.ctx.lineTo(xs[0], ys[0]);
    for (let i = 0; i < count - 1; i++) {
      const midX = (xs[i] + xs[i + 1]) / 2;
      this.ctx.bezierCurveTo(midX, ys[i], midX, ys[i + 1], xs[i + 1], ys[i + 1]);
    }
    this.ctx.lineTo(xs[count - 1], h - padBottom);
    this.ctx.closePath();
    this.ctx.fillStyle = areaGrad;
    this.ctx.fill();

    // Smooth wave stroke
    const lineGrad = this.ctx.createLinearGradient(padX, 0, w - padX, 0);
    lineGrad.addColorStop(0, '#38BDF8');
    lineGrad.addColorStop(0.6, '#2DD4BF');
    lineGrad.addColorStop(1, '#0A59F7');

    this.ctx.beginPath();
    this.ctx.moveTo(xs[0], ys[0]);
    for (let i = 0; i < count - 1; i++) {
      const midX = (xs[i] + xs[i + 1]) / 2;
      this.ctx.bezierCurveTo(midX, ys[i], midX, ys[i + 1], xs[i + 1], ys[i + 1]);
    }
    this.ctx.strokeStyle = lineGrad;
    this.ctx.lineWidth = 3;
    this.ctx.lineCap = 'round';
    this.ctx.stroke();

    // Luminous nodes
    for (let i = 0; i < count; i++) {
      this.ctx.fillStyle = this.isDark ? '#151D30' : '#FFFFFF';
      this.ctx.beginPath();
      this.ctx.arc(xs[i], ys[i], 5, 0, Math.PI * 2);
      this.ctx.fill();

      this.ctx.strokeStyle = i === count - 1 ? '#0A59F7' : '#2DD4BF';
      this.ctx.lineWidth = 2.5;
      this.ctx.beginPath();
      this.ctx.arc(xs[i], ys[i], 4.5, 0, Math.PI * 2);
      this.ctx.stroke();
    }
  }

  build() {
    Column({ space: 10 }) {
      Row() {
        Column({ space: 2 }) {
          Text('近 7 日节律波纹')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)
          Text('每日习惯达成率趋势')
            .fontSize(12)
            .fontColor(this.palette().textTertiary)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Text('0% – 100%')
          .fontSize(11)
          .fontColor(this.palette().textTertiary)
      }
      .width('100%')

      Canvas(this.ctx)
        .width('100%')
        .height(124)
        .onReady(() => {
          this.ready = true;
          this.drawWave();
        })

      Row() {
        ForEach(this.points, (pt: DayRhythmPoint, idx: number) => {
          Column({ space: 2 }) {
            Text(pt.weekdayLabel)
              .fontSize(11)
              .fontWeight(idx === this.points.length - 1 ? FontWeight.Bold : FontWeight.Regular)
              .fontColor(idx === this.points.length - 1
                ? this.palette().brandPrimary
                : this.palette().textTertiary)
            Text(`${Math.round(pt.ratio * 100)}%`)
              .fontSize(10)
              .fontColor(this.palette().textSecondary)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }, (pt: DayRhythmPoint) => pt.dateKey)
      }
      .width('100%')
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
