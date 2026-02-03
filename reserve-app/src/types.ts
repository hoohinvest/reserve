export type PayFrequency = 'biweekly' | 'weekly' | 'semimonthly' | 'monthly';

export type LeftoverMode = 'cc_then_reserve' | 'reserve_then_cc';

export type CategoryType = 'solid' | 'liquid';

export interface Category {
  id: string;
  name: string;
  type: CategoryType;
  monthlyAmount: number; // stored as monthly; per-paycheck computed
}

export interface SolidCategoryState {
  categoryId: string;
  paid: boolean;
}

export interface LiquidSpend {
  id: string;
  categoryId: string;
  amount: number;
  date: string; // ISO
  note?: string;
}

export interface Transfer {
  id: string;
  fromCategoryId: string;
  toCategoryId: string;
  amount: number;
  date: string;
}

export interface PaycheckPeriod {
  id: string;
  startDate: string; // ISO
  endDate: string;
  paycheckNumber: 1 | 2; // 1 or 2 for biweekly (1st or 2nd of month period)
  closed: boolean;
  closedAt?: string;
}

export interface UserSettings {
  payFrequency: PayFrequency;
  paycheckIncome: number;
  reserveTargetPerPaycheck: number;
  leftoverMode: LeftoverMode;
  onboardingComplete: boolean;
}

export interface Gamification {
  xp: number;
  streak: number;
  badges: string[]; // badge ids
  lastPaycheckCloseDate?: string;
}

export interface AppState {
  settings: UserSettings;
  categories: Category[];
  solidStates: Record<string, SolidCategoryState>; // keyed by paycheckPeriodId_categoryId
  liquidSpends: LiquidSpend[]; // all spends, filter by categoryId + date range
  transfers: Transfer[];
  paycheckPeriods: PaycheckPeriod[];
  currentPaycheckId: string | null;
  gamification: Gamification;
}

export const DEFAULT_SOLID_NAMES = [
  'Rent', 'Internet', 'Medical Debt', 'Student Loans',
  'Apple Card Minimum', 'Phone', 'Utilities',
];

export const DEFAULT_LIQUID_NAMES = [
  'Food/Groceries', 'Gas', 'Cursor', 'ChatGPT', 'Apple Music',
  'iCloud Storage', 'Opus Clips', 'Roth', 'Remaining CC Fee', 'Misc',
];

export const BADGE_IDS = {
  FIRST_SPEND: 'first_spend',
  FIRST_GREEN: 'first_green',
  STREAK_3: 'streak_3',
  RESERVE_TARGET: 'reserve_target',
} as const;
