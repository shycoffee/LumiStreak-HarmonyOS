import { DailySummary, HabitProgressView, ThemePreference } from '../model/HabitModels';
import { DesignTokens, MINERAL_TONES, MineralTone, ThemePalette } from '../theme/DesignTokens';
import { ServiceCardPreview } from '../components/ServiceCardPreview';

interface ThemeOption {
  id: ThemePreference;
  label: string;
  desc: string;
}

const THEME_OPTIONS: ThemeOption[] = [
  { id: 'system', label: '跟随系统', desc: '自适应鸿蒙深浅色' },
  { id: 'light', label: '宣纸晨光', desc: '温润暖白微光质感' },
  { id: 'dark', label: '星夜琉璃', desc: '深邃琉璃霓虹光环' }
];

@Component
export struct StudioView {
  @Prop summary: DailySummary;
  @Prop items: HabitProgressView[];
  @Prop themePref: ThemePreference;
  @Prop isDark: boolean;

  onChangeTheme: (pref: ThemePreference) => void = () => {};
  onResetDemo: () => void = () => {};
  onExportSummary: () => void = () => {};

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Column({ space: 2 }) {
          Text('灵感空间')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)
          Text('东方光韵主题 · 鸿蒙卡片与偏好设置')
            .fontSize(13)
            .fontColor(this.palette().textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        // Adaptive Theme Selector
        Column({ space: 12 }) {
          Text('界面光影主题')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)

          Row({ space: 10 }) {
            ForEach(THEME_OPTIONS, (opt: ThemeOption) => {
              Column({ space: 4 }) {
                Text(opt.label)
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.themePref === opt.id
                    ? '#FFFFFF'
                    : this.palette().textPrimary)
                Text(opt.desc)
                  .fontSize(10)
                  .fontColor(this.themePref === opt.id
                    ? '#E0F2FE'
                    : this.palette().textTertiary)
                  .textAlign(TextAlign.Center)
              }
              .layoutWeight(1)
              .padding({ left: 8, right: 8, top: 12, bottom: 12 })
              .borderRadius(16)
              .backgroundColor(this.themePref === opt.id
                ? this.palette().brandPrimary
                : this.palette().pillBg)
              .onClick(() => this.onChangeTheme(opt.id))
            }, (opt: ThemeOption) => opt.id)
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(18)
        .borderRadius(DesignTokens.RADIUS_CARD)
        .backgroundColor(this.palette().cardBg)
        .border({ width: 1, color: this.palette().cardBorder })

        // Live HarmonyOS Service Card Preview
        ServiceCardPreview({
          summary: this.summary,
          items: this.items,
          isDark: this.isDark
        })

        // Design Language Showcase Card
        Column({ space: 12 }) {
          Text('「东方光韵」设计语言')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)

          Text('基于 HarmonyOS NEXT 原生 ArkUI 打造：以东方宣纸与星夜琉璃为底色，结合六种传统矿物光色与流畅弹簧微动效，让每一次日常坚持都如点亮星环般赏心悦目。')
            .fontSize(13)
            .lineHeight(20)
            .fontColor(this.palette().textSecondary)

          Row({ space: 8 }) {
            ForEach(MINERAL_TONES, (tone: MineralTone) => {
              Column({ space: 4 }) {
                Row()
                  .width(28)
                  .height(28)
                  .borderRadius(14)
                  .linearGradient({
                    angle: 135,
                    colors: [[tone.glow, 0.0], [tone.primary, 1.0]]
                  })
                Text(tone.name.slice(0, 2))
                  .fontSize(10)
                  .fontColor(this.palette().textTertiary)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
            }, (tone: MineralTone) => tone.id)
          }
          .width('100%')
          .padding({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(18)
        .borderRadius(DesignTokens.RADIUS_CARD)
        .backgroundColor(this.palette().cardBg)
        .border({ width: 1, color: this.palette().cardBorder })

        // Local Data Management
        Column({ space: 10 }) {
          Text('本地隐私数据')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.palette().textPrimary)

          Text('所有习惯与打卡记录均仅保存在本地 HarmonyOS Preferences 中，100% 离线可用，零广告、零云端追踪。')
            .fontSize(12)
            .lineHeight(18)
            .fontColor(this.palette().textSecondary)

          Row({ space: 10 }) {
            Button('生成数据快照')
              .layoutWeight(1)
              .height(42)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().textPrimary)
              .backgroundColor(this.palette().pillBg)
              .borderRadius(DesignTokens.RADIUS_PILL)
              .onClick(() => this.onExportSummary())

            Button('重置示例数据')
              .layoutWeight(1)
              .height(42)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().danger)
              .backgroundColor(this.isDark ? '#36131E' : '#FDECF0')
              .borderRadius(DesignTokens.RADIUS_PILL)
              .onClick(() => this.onResetDemo())
          }
          .width('100%')
          .margin({ top: 4 })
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
