/**
 * Pure date helpers for LumiStreak.
 * Uses local calendar date keys in YYYY-MM-DD format.
 */

const WEEKDAYS_CN: string[] = ['日', '一', '二', '三', '四', '五', '六'];

export function pad2(n: number): string {
  return n < 10 ? `0${n}` : `${n}`;
}

export function formatDateKey(date: Date): string {
  const year = date.getFullYear();
  const month = pad2(date.getMonth() + 1);
  const day = pad2(date.getDate());
  return `${year}-${month}-${day}`;
}

export function getTodayKey(now: Date = new Date()): string {
  return formatDateKey(now);
}

export function parseDateKey(dateKey: string): Date {
  const parts = dateKey.split('-');
  if (parts.length !== 3) {
    return new Date();
  }
  const year = Number.parseInt(parts[0], 10);
  const month = Number.parseInt(parts[1], 10) - 1;
  const day = Number.parseInt(parts[2], 10);
  return new Date(year, month, day, 12, 0, 0, 0);
}

export function shiftDateKey(dateKey: string, deltaDays: number): string {
  const d = parseDateKey(dateKey);
  d.setDate(d.getDate() + deltaDays);
  return formatDateKey(d);
}

export function getPastDateKeys(endDateKey: string, count: number): string[] {
  const result: string[] = [];
  for (let i = count - 1; i >= 0; i--) {
    result.push(shiftDateKey(endDateKey, -i));
  }
  return result;
}

export function getWeekdayShort(dateKey: string): string {
  const d = parseDateKey(dateKey);
  return `周${WEEKDAYS_CN[d.getDay()]}`;
}

export function getDisplayDateHeader(now: Date = new Date()): string {
  const month = now.getMonth() + 1;
  const day = now.getDate();
  const wk = WEEKDAYS_CN[now.getDay()];
  return `${month}月${day}日 · 星期${wk}`;
}

export function getTimeGreeting(now: Date = new Date()): string {
  const h = now.getHours();
  if (h < 6) {
    return '夜色静谧';
  }
  if (h < 11) {
    return '早安，开启今日光环';
  }
  if (h < 14) {
    return '午安，保持平稳节律';
  }
  if (h < 18) {
    return '午后微光，继续前行';
  }
  if (h < 22) {
    return '晚间时光，点亮星轨';
  }
  return '星夜将深，温柔收尾';
}

export function formatTimerSeconds(totalSeconds: number): string {
  const safe = totalSeconds < 0 ? 0 : Math.floor(totalSeconds);
  const mins = Math.floor(safe / 60);
  const secs = safe % 60;
  return `${pad2(mins)}:${pad2(secs)}`;
}
