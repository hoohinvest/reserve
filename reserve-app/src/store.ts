import type {
  AppState,
  Category,
  LeftoverMode,
  LiquidSpend,
  PaycheckPeriod,
  PayFrequency,
  SolidCategoryState,
  Transfer,
  UserSettings,
} from './types';
import {
  DEFAULT_SOLID_NAMES,
  DEFAULT_LIQUID_NAMES,
  BADGE_IDS,
} from './types';
import { getPaycheckPeriodsForYear, getCurrentPaycheckPeriod, isDateInRange } from './utils/dates';

const STORAGE_KEY = 'reserve-app-state';

export function generateId(): string {
  return `${Date.now()}-${Math.random().toString(36).slice(2, 9)}`;
}

function createInitialState(): AppState {
  const categories: Category[] = [
    ...DEFAULT_SOLID_NAMES.map((name, i) => ({
      id: `solid-${i}`,
      name,
      type: 'solid' as const,
      monthlyAmount: name === 'Rent' ? 1200 : name === 'Utilities' ? 150 : 50,
    })),
    ...DEFAULT_LIQUID_NAMES.map((name, i) => ({
      id: `liquid-${i}`,
      name,
      type: 'liquid' as const,
      monthlyAmount: name === 'Food/Groceries' ? 400 : name === 'Gas' ? 120 : 30,
    })),
  ];
  const year = new Date().getFullYear();
  const periods = getPaycheckPeriodsForYear(year, 'biweekly').map((p, i) => ({
    id: `pay-${year}-${i}`,
    startDate: p.start,
    endDate: p.end,
    paycheckNumber: p.number,
    closed: false,
  }));
  const current = getCurrentPaycheckPeriod('biweekly', periods);
  const currentPaycheckId = current
    ? periods.find(
        (pp) =>
          pp.startDate === current.start &&
          pp.endDate === current.end
      )?.id ?? periods[0]?.id ?? null
    : periods[0]?.id ?? null;

  return {
    settings: {
      payFrequency: 'biweekly',
      paycheckIncome: 2600,
      reserveTargetPerPaycheck: 200,
      leftoverMode: 'reserve_then_cc',
      onboardingComplete: false,
    },
    categories,
    solidStates: {},
    liquidSpends: [],
    transfers: [],
    paycheckPeriods: periods,
    currentPaycheckId,
    gamification: { xp: 0, streak: 0, badges: [] },
  };
}

function loadState(): AppState {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return createInitialState();
    const parsed = JSON.parse(raw) as AppState;
    const year = new Date().getFullYear();
    const existingYearPeriods = parsed.paycheckPeriods?.filter(
      (p: PaycheckPeriod) => p.startDate.startsWith(String(year))
    ) ?? [];
    if (existingYearPeriods.length === 0) {
      const periods = getPaycheckPeriodsForYear(year, parsed.settings?.payFrequency ?? 'biweekly').map((p, i) => ({
        id: `pay-${year}-${i}`,
        startDate: p.start,
        endDate: p.end,
        paycheckNumber: p.number,
        closed: (parsed.paycheckPeriods ?? []).some(
          (old: PaycheckPeriod) => old.startDate === p.start && old.closed
        ),
        closedAt: undefined,
      }));
      parsed.paycheckPeriods = [...(parsed.paycheckPeriods ?? []).filter((p: PaycheckPeriod) => !p.startDate.startsWith(String(year))), ...periods];
    }
    const current = getCurrentPaycheckPeriod(parsed.settings?.payFrequency ?? 'biweekly', parsed.paycheckPeriods ?? []);
    if (current && !parsed.currentPaycheckId) {
      const match = (parsed.paycheckPeriods ?? []).find(
        (p: PaycheckPeriod) => p.startDate === current.start && p.endDate === current.end
      );
      if (match) parsed.currentPaycheckId = match.id;
    }
    return parsed;
  } catch {
    return createInitialState();
  }
}

let state: AppState = loadState();
const listeners: Set<() => void> = new Set();

function persist() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch (_) {}
  listeners.forEach((f) => f());
}

export function subscribe(listener: () => void): () => void {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

export function getState(): AppState {
  return state;
}

export function setState(partial: Partial<AppState>) {
  state = { ...state, ...partial };
  persist();
}

export function setCurrentPaycheckId(periodId: string | null) {
  state.currentPaycheckId = periodId;
  persist();
}

export function updateSettings(settings: Partial<UserSettings>) {
  state.settings = { ...state.settings, ...settings };
  persist();
}

export function completeOnboarding(settings: {
  payFrequency: PayFrequency;
  paycheckIncome: number;
  reserveTargetPerPaycheck: number;
  leftoverMode: LeftoverMode;
}) {
  state.settings = {
    ...state.settings,
    ...settings,
    onboardingComplete: true,
  };
  persist();
}

export function getSolidCategories(): Category[] {
  return state.categories.filter((c) => c.type === 'solid');
}

export function getLiquidCategories(): Category[] {
  return state.categories.filter((c) => c.type === 'liquid');
}

export function getSolidStateKey(periodId: string, categoryId: string): string {
  return `${periodId}_${categoryId}`;
}

export function getSolidState(periodId: string, categoryId: string): SolidCategoryState | undefined {
  return state.solidStates[getSolidStateKey(periodId, categoryId)];
}

export function setSolidPaid(periodId: string, categoryId: string, paid: boolean) {
  const key = getSolidStateKey(periodId, categoryId);
  state.solidStates = {
    ...state.solidStates,
    [key]: { categoryId, paid },
  };
  persist();
}

export function getLiquidSpendsForPeriod(categoryId: string, start: string, end: string): LiquidSpend[] {
  return (state.liquidSpends ?? []).filter(
    (s) => s.categoryId === categoryId && isDateInRange(s.date, start, end)
  );
}

export function addLiquidSpend(categoryId: string, amount: number, date: string, note?: string) {
  const spend: LiquidSpend = {
    id: generateId(),
    categoryId,
    amount,
    date,
    note,
  };
  state.liquidSpends = [...(state.liquidSpends ?? []), spend];
  state.gamification = { ...state.gamification, xp: state.gamification.xp + 1 };
  if (!state.gamification.badges.includes(BADGE_IDS.FIRST_SPEND)) {
    state.gamification.badges = [...state.gamification.badges, BADGE_IDS.FIRST_SPEND];
  }
  persist();
}

export function addTransfer(fromCategoryId: string, toCategoryId: string, amount: number) {
  const t: Transfer = {
    id: generateId(),
    fromCategoryId,
    toCategoryId,
    amount,
    date: new Date().toISOString().slice(0, 10),
  };
  state.transfers = [...(state.transfers ?? []), t];
  const fromCat = state.categories.find((c) => c.id === fromCategoryId);
  const toCat = state.categories.find((c) => c.id === toCategoryId);
  if (fromCat && toCat) {
    state.categories = state.categories.map((c) => {
      if (c.id === fromCategoryId) return { ...c, monthlyAmount: Math.max(0, c.monthlyAmount - amount) };
      if (c.id === toCategoryId) return { ...c, monthlyAmount: c.monthlyAmount + amount };
      return c;
    });
  }
  persist();
}

export function updateCategoryMonthlyAmount(categoryId: string, monthlyAmount: number) {
  state.categories = state.categories.map((c) =>
    c.id === categoryId ? { ...c, monthlyAmount } : c
  );
  persist();
}

export function closePaycheck(periodId: string, isGreen: boolean, reserveMetTarget?: boolean) {
  const period = state.paycheckPeriods.find((p) => p.id === periodId);
  if (!period || period.closed) return;
  const now = new Date().toISOString();
  state.paycheckPeriods = state.paycheckPeriods.map((p) =>
    p.id === periodId ? { ...p, closed: true, closedAt: now } : p
  );
  const g = state.gamification;
  if (isGreen) {
    let badges = g.badges.includes(BADGE_IDS.FIRST_GREEN) ? g.badges : [...g.badges, BADGE_IDS.FIRST_GREEN];
    if (g.streak + 1 >= 3 && !badges.includes(BADGE_IDS.STREAK_3)) badges = [...badges, BADGE_IDS.STREAK_3];
    if (reserveMetTarget && !badges.includes(BADGE_IDS.RESERVE_TARGET)) badges = [...badges, BADGE_IDS.RESERVE_TARGET];
    state.gamification = {
      ...g,
      xp: g.xp + 10,
      streak: g.streak + 1,
      lastPaycheckCloseDate: now.slice(0, 10),
      badges,
    };
  } else {
    state.gamification = { ...g, streak: 0 };
  }
  persist();
}

export function seedDemoData() {
  state = createInitialState();
  state.settings.onboardingComplete = true;
  state.settings.paycheckIncome = 3200;
  state.settings.reserveTargetPerPaycheck = 250;
  state.settings.leftoverMode = 'reserve_then_cc';
  const period = state.paycheckPeriods[0];
  if (period) {
    state.currentPaycheckId = period.id;
    state.liquidSpends = [
      { id: generateId(), categoryId: 'liquid-0', amount: 45, date: period.startDate, note: 'Groceries' },
      { id: generateId(), categoryId: 'liquid-1', amount: 35, date: period.startDate, note: 'Gas' },
      { id: generateId(), categoryId: 'liquid-2', amount: 20, date: period.startDate, note: 'Cursor' },
    ];
    state.gamification = { xp: 15, streak: 1, badges: [BADGE_IDS.FIRST_SPEND, BADGE_IDS.FIRST_GREEN] };
  }
  persist();
}
