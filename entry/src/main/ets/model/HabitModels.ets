/**
 * Core Domain Models for LumiStreak (鸿光习惯)
 */

export type HabitKind = 'check' | 'count' | 'timer';

export type TimeSlot = 'morning' | 'daytime' | 'evening' | 'anytime';

export type ThemePreference = 'system' | 'light' | 'dark';

export interface Habit {
  id: string;
  title: string;
  subtitle: string;
  glyph: string;          // Crisp visual emblem / emoji
  toneId: string;         // MineralTone id: azure | jade | amber | coral | iris | indigo
  kind: HabitKind;        // check (1-tap), count (incremental), timer (focus minutes)
  targetValue: number;    // 1 for check, N for count, minutes for timer
  unit: string;           // '次' | '杯' | '分钟' | '页' | '公里'
  timeSlot: TimeSlot;
  createdAt: string;      // YYYY-MM-DD
  archived: boolean;
}

export interface HabitRecord {
  habitId: string;
  dateKey: string;        // YYYY-MM-DD
  value: number;          // Current accumulated value for this date
  completed: boolean;
  updatedAt: number;      // Epoch ms
}

export interface HabitTemplate {
  title: string;
  subtitle: string;
  glyph: string;
  toneId: string;
  kind: HabitKind;
  targetValue: number;
  unit: string;
  timeSlot: TimeSlot;
}

export interface HabitProgressView {
  habit: Habit;
  todayValue: number;
  ratio: number;          // 0..1
  completed: boolean;
  currentStreak: number;
  bestStreak: number;
  totalCompletedDays: number;
}

export interface DailySummary {
  dateKey: string;
  totalHabits: number;
  completedHabits: number;
  ratio: number;          // 0..1
  activeStreakDays: number;
}

export interface HeatmapCell {
  dateKey: string;
  ratio: number;          // 0..1
  completedCount: number;
  totalCount: number;
  level: number;          // 0..4
}

export interface DayRhythmPoint {
  dateKey: string;
  weekdayLabel: string;
  ratio: number;          // 0..1
  completedCount: number;
  totalCount: number;
}

export interface GlobalInsights {
  bestStreakAcrossAll: number;
  totalCheckIns: number;
  weeklyAverageRate: number;   // 0..100
  perfectDaysLast30: number;
  heatmap90: HeatmapCell[];
  rhythm7: DayRhythmPoint[];
}

export interface TimeSlotOption {
  id: string;
  label: string;
}

export const TIME_SLOT_FILTERS: TimeSlotOption[] = [
  { id: 'all', label: '全部光环' },
  { id: 'morning', label: '晨光' },
  { id: 'daytime', label: '日间' },
  { id: 'evening', label: '星夜' },
  { id: 'done', label: '已点亮' }
];

export const HABIT_GLYPHS: string[] = [
  '💧', '📖', '🧘', '🏃', '🌙', '✍️', '🎧', '🌿',
  '☀️', '🧠', '💪', '🍵', '🎯', '🎨', '🚶', '✨'
];

export function getTimeSlotLabel(slot: TimeSlot): string {
  if (slot === 'morning') {
    return '晨光时段';
  }
  if (slot === 'daytime') {
    return '日间时段';
  }
  if (slot === 'evening') {
    return '星夜时段';
  }
  return '全天自由';
}
