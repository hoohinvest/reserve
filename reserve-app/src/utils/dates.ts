import type { PayFrequency } from '../types';

export function getPaycheckPeriodsForYear(year: number, frequency: PayFrequency): { start: string; end: string; number: 1 | 2 }[] {
  const periods: { start: string; end: string; number: 1 | 2 }[] = [];
  if (frequency === 'biweekly') {
    // Start from first Monday of year (common payday)
    const firstDay = new Date(year, 0, 1);
    let firstMonday = 1;
    const dayOfWeek = firstDay.getDay();
    if (dayOfWeek > 1) firstMonday += 8 - dayOfWeek;
    else if (dayOfWeek === 0) firstMonday += 1;
    let d = new Date(year, 0, firstMonday);
    let num: 1 | 2 = 1;
    while (d.getFullYear() === year || d.getFullYear() === year - 1 && periods.length === 0) {
      const start = d.toISOString().slice(0, 10);
      d.setDate(d.getDate() + 13);
      const end = new Date(d);
      end.setDate(end.getDate() - 1);
      periods.push({ start, end: end.toISOString().slice(0, 10), number: num });
      num = num === 1 ? 2 : 1;
      d.setDate(d.getDate() + 1);
    }
  } else if (frequency === 'weekly') {
    const firstDay = new Date(year, 0, 1);
    let firstMonday = 1;
    const dayOfWeek = firstDay.getDay();
    if (dayOfWeek > 1) firstMonday += 8 - dayOfWeek;
    else if (dayOfWeek === 0) firstMonday += 1;
    let d = new Date(year, 0, firstMonday);
    let n = 1;
    while (d.getFullYear() <= year) {
      const start = d.toISOString().slice(0, 10);
      const endD = new Date(d);
      endD.setDate(endD.getDate() + 6);
      periods.push({ start, end: endD.toISOString().slice(0, 10), number: n === 1 ? 1 : 2 });
      d.setDate(d.getDate() + 7);
      n = n === 1 ? 2 : 1;
    }
  } else if (frequency === 'semimonthly') {
    for (let m = 0; m < 12; m++) {
      periods.push(
        { start: `${year}-${String(m + 1).padStart(2, '0')}-01`, end: `${year}-${String(m + 1).padStart(2, '0')}-15`, number: 1 },
        { start: `${year}-${String(m + 1).padStart(2, '0')}-16`, end: new Date(year, m + 1, 0).toISOString().slice(0, 10), number: 2 },
      );
    }
  } else {
    for (let m = 0; m < 12; m++) {
      periods.push({
        start: `${year}-${String(m + 1).padStart(2, '0')}-01`,
        end: new Date(year, m + 1, 0).toISOString().slice(0, 10),
        number: 1,
      });
    }
  }
  return periods.filter(p => p.start.startsWith(String(year)));
}

export function getCurrentPaycheckPeriod(
  frequency: PayFrequency,
  existingPeriods: { id: string; startDate: string; endDate: string }[]
): { start: string; end: string; number: 1 | 2 } | null {
  const today = new Date().toISOString().slice(0, 10);
  const year = new Date().getFullYear();
  const periods = getPaycheckPeriodsForYear(year, frequency);
  const current = periods.find(p => p.start <= today && p.end >= today);
  if (current) return current;
  const next = periods.find(p => p.start > today);
  return next ?? periods[periods.length - 1] ?? null;
}

export function isDateInRange(date: string, start: string, end: string): boolean {
  return date >= start && date <= end;
}

export function getMonthName(monthIndex: number): string {
  return new Date(2000, monthIndex, 1).toLocaleString('en-US', { month: 'short' });
}
