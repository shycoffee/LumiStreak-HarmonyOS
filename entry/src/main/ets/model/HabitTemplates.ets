import { Habit, HabitTemplate } from './HabitModels';

export const CURATED_TEMPLATES: HabitTemplate[] = [
  {
    title: '晨间饮水',
    subtitle: '唤醒身体微循环',
    glyph: '💧',
    toneId: 'azure',
    kind: 'count',
    targetValue: 6,
    unit: '杯',
    timeSlot: 'morning'
  },
  {
    title: '深度阅读',
    subtitle: '远离碎片信息流',
    glyph: '📖',
    toneId: 'amber',
    kind: 'timer',
    targetValue: 20,
    unit: '分钟',
    timeSlot: 'evening'
  },
  {
    title: '正念呼吸',
    subtitle: '给大脑留白十分钟',
    glyph: '🧘',
    toneId: 'jade',
    kind: 'timer',
    targetValue: 10,
    unit: '分钟',
    timeSlot: 'morning'
  },
  {
    title: '户外快走',
    subtitle: '沐浴自然光与清风',
    glyph: '🏃',
    toneId: 'coral',
    kind: 'check',
    targetValue: 1,
    unit: '次',
    timeSlot: 'daytime'
  },
  {
    title: '星夜早睡',
    subtitle: '23:00 前放下屏幕',
    glyph: '🌙',
    toneId: 'iris',
    kind: 'check',
    targetValue: 1,
    unit: '次',
    timeSlot: 'evening'
  },
  {
    title: '三行微日记',
    subtitle: '记录今日微光瞬间',
    glyph: '✍️',
    toneId: 'indigo',
    kind: 'check',
    targetValue: 1,
    unit: '篇',
    timeSlot: 'evening'
  },
  {
    title: '英语精听',
    subtitle: '每天一点语感积累',
    glyph: '🎧',
    toneId: 'azure',
    kind: 'timer',
    targetValue: 15,
    unit: '分钟',
    timeSlot: 'daytime'
  },
  {
    title: '零添加糖',
    subtitle: '保持轻盈与好气色',
    glyph: '🌿',
    toneId: 'jade',
    kind: 'check',
    targetValue: 1,
    unit: '天',
    timeSlot: 'anytime'
  }
];

export function createStarterHabits(todayKey: string): Habit[] {
  return [
    {
      id: 'habit_water',
      title: '轻盈饮水',
      subtitle: '每日 6 杯温水补充',
      glyph: '💧',
      toneId: 'azure',
      kind: 'count',
      targetValue: 6,
      unit: '杯',
      timeSlot: 'morning',
      createdAt: todayKey,
      archived: false
    },
    {
      id: 'habit_meditate',
      title: '正念呼吸',
      subtitle: '沉浸式专注冥想',
      glyph: '🧘',
      toneId: 'jade',
      kind: 'timer',
      targetValue: 10,
      unit: '分钟',
      timeSlot: 'morning',
      createdAt: todayKey,
      archived: false
    },
    {
      id: 'habit_read',
      title: '深度阅读',
      subtitle: '纸书或长文静心读',
      glyph: '📖',
      toneId: 'amber',
      kind: 'timer',
      targetValue: 20,
      unit: '分钟',
      timeSlot: 'evening',
      createdAt: todayKey,
      archived: false
    },
    {
      id: 'habit_walk',
      title: '活力运动',
      subtitle: '拉伸、慢跑或快走',
      glyph: '🏃',
      toneId: 'coral',
      kind: 'check',
      targetValue: 1,
      unit: '次',
      timeSlot: 'daytime',
      createdAt: todayKey,
      archived: false
    },
    {
      id: 'habit_sleep',
      title: '星夜好眠',
      subtitle: '23:00 前进入休眠',
      glyph: '🌙',
      toneId: 'iris',
      kind: 'check',
      targetValue: 1,
      unit: '次',
      timeSlot: 'evening',
      createdAt: todayKey,
      archived: false
    },
    {
      id: 'habit_journal',
      title: '微光随记',
      subtitle: '记下今日值得感谢的事',
      glyph: '✍️',
      toneId: 'indigo',
      kind: 'check',
      targetValue: 1,
      unit: '篇',
      timeSlot: 'evening',
      createdAt: todayKey,
      archived: false
    }
  ];
}
