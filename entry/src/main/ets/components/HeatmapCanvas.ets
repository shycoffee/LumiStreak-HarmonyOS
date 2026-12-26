import { HeatmapCell } from '../model/HabitModels';
import { DesignTokens, ThemePalette } from '../theme/DesignTokens';

/**
 * 「光年热力矩阵 · HeatmapCanvas」
 *
 * Custom Canvas 91-day (13 weeks x 7 days) luminous habit intensity matrix.
 */
@Component
export struct HeatmapCanvas {
  @Prop cells: HeatmapCell[];
  @Prop isDark: boolean;
  @Prop @Watch('onCellsChanged') refreshTick: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onCellsChanged(): void {
    if (this.ready) {
      this.drawHeatmap();
    }
  }

  private levelColor(level: number): string {
    if (this.isDark) {
      if (level <= 0) {
        return '#1D2740';
      }
      if (level === 1) {
        return '#153F4B';
      }
      if (level === 2) {
        return '#0F6B73';
      }
      if (level === 3) {
        return '#14A39B';
      }
      return '#2DD4BF';
    } else {
      if (level <= 0) {
        return '#ECEAE2';
      }
      if (level === 1) {
        return '#BEEFE8';
      }
      if (level === 2) {
        return '#6CD8CA';
      }
      if (level === 3) {
        return '#1AB4A5';
      }
      return '#0A59F7';
    }
  }

  private drawRoundedRect(x: number, y: number, w: number, h: number, r: number): void {
    this.ctx.beginPath();
    this.ctx.moveTo(x + r, y);
    this.ctx.lineTo(x + w - r, y);
    this.ctx.quadraticCurveTo(x + w, y, x + w, y + r);
    this.ctx.lineTo(x + w, y + h - r);
    this.ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
    this.ctx.lineTo(x + r, y + h);
    this.ctx.quadraticCurveTo(x, y + h, x, y + h - r);
    this.ctx.lineTo(x, y + r);
    this.ctx.quadraticCurveTo(x, y, x + r, y);
    this.ctx.closePath();
    this.ctx.fill();
  }

  private drawHeatmap(): void {
    const w = this.ctx.width;
    const h = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);

    const cols = 13;
    const rows = 7;
    const gap = 5;
    const cellW = Math.floor((w - gap * (cols - 1)) / cols);
    const cellH = Math.floor((h - gap * (rows - 1)) / rows);
    const size = Math.max(8, Math.min(cellW, cellH));
    const totalW = cols * size + (cols - 1) * gap;
    const totalH = rows * size + (rows - 1) * gap;
    const offsetX = Math.floor((w - totalW) / 2);
    const offsetY = Math.floor((h - totalH) / 2);
    const radius = Math.max(3, size * 0.28);

    for (let i = 0; i < this.cells.length && i < cols * rows; i++) {
      const col = Math.floor(i / rows);
      const row = i % rows;
      const x = offsetX + col * (size + gap);
      const y = offsetY + row * (size + gap);
      this.ctx.fillStyle = this.levelColor(this.cells[i].level);
      this.drawRoundedRect(x, y, size, size, radius);
    }
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 2 }) {
          Text('90 日光年热力图')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)
          Text('每一格微光都是坚持的印记')
            .fontSize(12)
            .fontColor(this.palette().textTertiary)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Row({ space: 4 }) {
          Text('少')
            .fontSize(10)
            .fontColor(this.palette().textTertiary)
          ForEach([0, 1, 2, 3, 4], (lv: number) => {
            Row()
              .width(10)
              .height(10)
              .borderRadius(3)
              .backgroundColor(this.levelColor(lv))
          }, (lv: number) => `${lv}`)
          Text('满')
            .fontSize(10)
            .fontColor(this.palette().textTertiary)
        }
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')

      Canvas(this.ctx)
        .width('100%')
        .height(136)
        .onReady(() => {
          this.ready = true;
          this.drawHeatmap();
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
