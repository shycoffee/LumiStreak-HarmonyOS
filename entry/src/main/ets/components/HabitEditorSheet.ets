import {
  HABIT_GLYPHS,
  Habit,
  HabitKind,
  HabitTemplate,
  TimeSlot
} from '../model/HabitModels';
import { CURATED_TEMPLATES } from '../model/HabitTemplates';
import { DesignTokens, MINERAL_TONES, MineralTone, ThemePalette } from '../theme/DesignTokens';
import { getTodayKey } from '../utils/DateUtils';

interface KindChoice {
  id: HabitKind;
  label: string;
  defaultUnit: string;
  defaultTarget: number;
}

interface SlotChoice {
  id: TimeSlot;
  label: string;
}

const KIND_CHOICES: KindChoice[] = [
  { id: 'check', label: '轻触打卡', defaultUnit: '次', defaultTarget: 1 },
  { id: 'count', label: '多次计数', defaultUnit: '杯', defaultTarget: 6 },
  { id: 'timer', label: '光环专注', defaultUnit: '分钟', defaultTarget: 15 }
];

const SLOT_CHOICES: SlotChoice[] = [
  { id: 'morning', label: '晨光' },
  { id: 'daytime', label: '日间' },
  { id: 'evening', label: '星夜' },
  { id: 'anytime', label: '全天' }
];

/**
 * 「习惯创建与编辑弹层 · HabitEditorSheet」
 *
 * HarmonyOS half-sheet modal supporting one-tap curated templates
 * and full customization of glyph, Oriental Mineral color, type, and target.
 */
@Component
export struct HabitEditorSheet {
  @Prop editingHabit: Habit | null = null;
  @Prop isDark: boolean;

  onSave: (habit: Habit, isNew: boolean) => void = () => {};
  onDelete: (habitId: string) => void = () => {};
  onClose: () => void = () => {};

  @State private title: string = '';
  @State private subtitle: string = '';
  @State private glyph: string = '✨';
  @State private toneId: string = 'azure';
  @State private kind: HabitKind = 'check';
  @State private targetValue: number = 1;
  @State private unit: string = '次';
  @State private timeSlot: TimeSlot = 'morning';

  aboutToAppear(): void {
    if (this.editingHabit) {
      this.title = this.editingHabit.title;
      this.subtitle = this.editingHabit.subtitle;
      this.glyph = this.editingHabit.glyph;
      this.toneId = this.editingHabit.toneId;
      this.kind = this.editingHabit.kind;
      this.targetValue = this.editingHabit.targetValue;
      this.unit = this.editingHabit.unit;
      this.timeSlot = this.editingHabit.timeSlot;
    }
  }

  private applyTemplate(tpl: HabitTemplate): void {
    this.title = tpl.title;
    this.subtitle = tpl.subtitle;
    this.glyph = tpl.glyph;
    this.toneId = tpl.toneId;
    this.kind = tpl.kind;
    this.targetValue = tpl.targetValue;
    this.unit = tpl.unit;
    this.timeSlot = tpl.timeSlot;
  }

  private handleSave(): void {
    const cleanTitle = this.title.trim();
    if (cleanTitle.length === 0) {
      return;
    }
    const isNew = this.editingHabit === null;
    const result: Habit = {
      id: this.editingHabit ? this.editingHabit.id : `habit_${Date.now()}`,
      title: cleanTitle,
      subtitle: this.subtitle.trim().length > 0 ? this.subtitle.trim() : '每日微光坚持',
      glyph: this.glyph,
      toneId: this.toneId,
      kind: this.kind,
      targetValue: this.kind === 'check' ? 1 : Math.max(1, this.targetValue),
      unit: this.unit,
      timeSlot: this.timeSlot,
      createdAt: this.editingHabit ? this.editingHabit.createdAt : getTodayKey(),
      archived: false
    };
    this.onSave(result, isNew);
  }

  build() {
    Column({ space: 14 }) {
      Row()
        .width(40)
        .height(4)
        .borderRadius(2)
        .backgroundColor(this.palette().divider)

      // Header
      Row() {
        Text(this.editingHabit ? '编辑习惯光环' : '新建习惯光环')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.palette().textPrimary)
        Blank()
        Text('取消')
          .fontSize(14)
          .fontColor(this.palette().textSecondary)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .onClick(() => this.onClose())
      }
      .width('100%')

      Scroll() {
        Column({ space: 16 }) {
          // One-tap curated templates (only when creating new)
          if (!this.editingHabit) {
            Column({ space: 8 }) {
              Text('精选灵感模板（轻触快速填入）')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.palette().textSecondary)

              Scroll() {
                Row({ space: 8 }) {
                  ForEach(CURATED_TEMPLATES, (tpl: HabitTemplate) => {
                    Row({ space: 6 }) {
                      Text(tpl.glyph).fontSize(15)
                      Text(tpl.title)
                        .fontSize(13)
                        .fontColor(this.palette().textPrimary)
                    }
                    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                    .borderRadius(DesignTokens.RADIUS_PILL)
                    .backgroundColor(this.palette().pillBg)
                    .onClick(() => this.applyTemplate(tpl))
                  }, (tpl: HabitTemplate) => tpl.title)
                }
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }

          // Name & Subtitle inputs
          Column({ space: 8 }) {
            Text('习惯名称')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().textSecondary)

            TextInput({ placeholder: '例如：晨间饮水、深度阅读', text: this.title })
              .height(46)
              .fontSize(15)
              .fontColor(this.palette().textPrimary)
              .placeholderColor(this.palette().textTertiary)
              .backgroundColor(this.palette().pillBg)
              .borderRadius(14)
              .padding({ left: 14, right: 14 })
              .onChange((val: string) => {
                this.title = val;
              })

            TextInput({ placeholder: '一句话激励自己（可选）', text: this.subtitle })
              .height(42)
              .fontSize(13)
              .fontColor(this.palette().textPrimary)
              .placeholderColor(this.palette().textTertiary)
              .backgroundColor(this.palette().pillBg)
              .borderRadius(14)
              .padding({ left: 14, right: 14 })
              .onChange((val: string) => {
                this.subtitle = val;
              })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          // Mineral Color Palette
          Column({ space: 8 }) {
            Text('东方矿物光色')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().textSecondary)

            Row({ space: 10 }) {
              ForEach(MINERAL_TONES, (tone: MineralTone) => {
                Stack({ alignContent: Alignment.Center }) {
                  Row()
                    .width(34)
                    .height(34)
                    .borderRadius(17)
                    .linearGradient({
                      angle: 135,
                      colors: [[tone.glow, 0.0], [tone.primary, 1.0]]
                    })
                  if (this.toneId === tone.id) {
                    Text('✓')
                      .fontSize(14)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#FFFFFF')
                  }
                }
                .width(40)
                .height(40)
                .borderRadius(20)
                .border({
                  width: this.toneId === tone.id ? 2 : 0,
                  color: tone.primary
                })
                .onClick(() => {
                  this.toneId = tone.id;
                })
              }, (tone: MineralTone) => tone.id)
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          // Glyph selector
          Column({ space: 8 }) {
            Text('徽章图标')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().textSecondary)

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(HABIT_GLYPHS, (g: string) => {
                Stack({ alignContent: Alignment.Center }) {
                  Text(g).fontSize(20)
                }
                .width(42)
                .height(42)
                .margin({ right: 8, bottom: 8 })
                .borderRadius(14)
                .backgroundColor(this.glyph === g
                  ? DesignTokens.getSoftToneBg(this.toneId, this.isDark)
                  : this.palette().pillBg)
                .border({
                  width: this.glyph === g ? 1.5 : 0,
                  color: DesignTokens.getMineralTone(this.toneId).primary
                })
                .onClick(() => {
                  this.glyph = g;
                })
              }, (g: string) => g)
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          // Kind & Target
          Column({ space: 8 }) {
            Text('打卡方式与每日目标')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().textSecondary)

            Row({ space: 8 }) {
              ForEach(KIND_CHOICES, (kc: KindChoice) => {
                Text(kc.label)
                  .layoutWeight(1)
                  .textAlign(TextAlign.Center)
                  .fontSize(13)
                  .fontWeight(this.kind === kc.id ? FontWeight.Bold : FontWeight.Regular)
                  .fontColor(this.kind === kc.id ? '#FFFFFF' : this.palette().textSecondary)
                  .padding({ top: 10, bottom: 10 })
                  .borderRadius(14)
                  .backgroundColor(this.kind === kc.id
                    ? DesignTokens.getMineralTone(this.toneId).primary
                    : this.palette().pillBg)
                  .onClick(() => {
                    this.kind = kc.id;
                    this.unit = kc.defaultUnit;
                    this.targetValue = kc.defaultTarget;
                  })
              }, (kc: KindChoice) => kc.id)
            }
            .width('100%')

            if (this.kind !== 'check') {
              Row({ space: 12 }) {
                Text('每日目标')
                  .fontSize(13)
                  .fontColor(this.palette().textSecondary)
                Blank()
                Text('−')
                  .fontSize(18)
                  .fontColor(this.palette().textPrimary)
                  .width(34)
                  .height(34)
                  .textAlign(TextAlign.Center)
                  .borderRadius(17)
                  .backgroundColor(this.palette().pillBg)
                  .onClick(() => {
                    const step = this.kind === 'timer' ? 5 : 1;
                    this.targetValue = Math.max(1, this.targetValue - step);
                  })
                Text(`${this.targetValue} ${this.unit}`)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.palette().textPrimary)
                Text('+')
                  .fontSize(18)
                  .fontColor(this.palette().textPrimary)
                  .width(34)
                  .height(34)
                  .textAlign(TextAlign.Center)
                  .borderRadius(17)
                  .backgroundColor(this.palette().pillBg)
                  .onClick(() => {
                    const step = this.kind === 'timer' ? 5 : 1;
                    this.targetValue = Math.min(180, this.targetValue + step);
                  })
              }
              .width('100%')
              .padding({ top: 6 })
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          // Time slot
          Column({ space: 8 }) {
            Text('推荐时段')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.palette().textSecondary)

            Row({ space: 8 }) {
              ForEach(SLOT_CHOICES, (sc: SlotChoice) => {
                Text(sc.label)
                  .layoutWeight(1)
                  .textAlign(TextAlign.Center)
                  .fontSize(13)
                  .fontColor(this.timeSlot === sc.id
                    ? this.palette().textOnAccent
                    : this.palette().textSecondary)
                  .padding({ top: 9, bottom: 9 })
                  .borderRadius(DesignTokens.RADIUS_PILL)
                  .backgroundColor(this.timeSlot === sc.id
                    ? this.palette().pillActiveBg
                    : this.palette().pillBg)
                  .onClick(() => {
                    this.timeSlot = sc.id;
                  })
              }, (sc: SlotChoice) => sc.id)
            }
            .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
      }
      .constraintSize({ maxHeight: 430 })
      .scrollBar(BarState.Off)

      // Bottom Save / Delete actions
      Row({ space: 10 }) {
        if (this.editingHabit) {
          Button('删除')
            .height(48)
            .padding({ left: 18, right: 18 })
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.palette().danger)
            .backgroundColor(this.isDark ? '#36131E' : '#FDECF0')
            .borderRadius(DesignTokens.RADIUS_PILL)
            .onClick(() => {
              if (this.editingHabit) {
                this.onDelete(this.editingHabit.id);
              }
            })
        }

        Button(this.editingHabit ? '保存修改' : '点亮新光环')
          .layoutWeight(1)
          .height(48)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .backgroundColor(DesignTokens.getMineralTone(this.toneId).primary)
          .borderRadius(DesignTokens.RADIUS_PILL)
          .opacity(this.title.trim().length > 0 ? 1.0 : 0.45)
          .onClick(() => this.handleSave())
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12, bottom: 26 })
    .borderRadius({ topLeft: 28, topRight: 28 })
    .backgroundColor(this.palette().cardBgElevated)
  }

  private palette(): ThemePalette {
    return DesignTokens.getPalette(this.isDark);
  }
}
