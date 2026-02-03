import type { AppState, Category, PaycheckPeriod } from '../types';
import { monthlyToPerPaycheck } from './math';
import { isDateInRange } from './dates';
import { getLiquidSpendsForPeriod } from '../store';

export function getSolidTotalForPeriod(
  period: PaycheckPeriod,
  categories: Category[],
  frequency: AppState['settings']['payFrequency']
): number {
  const solid = categories.filter((c) => c.type === 'solid');
  return solid.reduce((sum, c) => {
    const perPaycheck = monthlyToPerPaycheck(c.monthlyAmount, frequency);
    return sum + perPaycheck;
  }, 0);
}

export function getLiquidSpentForPeriod(
  period: PaycheckPeriod,
  categoryId: string
): number {
  const spends = getLiquidSpendsForPeriod(categoryId, period.startDate, period.endDate);
  return spends.reduce((s, sp) => s + sp.amount, 0);
}

export function getLiquidBudgetForCategory(
  category: Category,
  frequency: AppState['settings']['payFrequency']
): number {
  return monthlyToPerPaycheck(category.monthlyAmount, frequency);
}

export function getTotalLiquidSpent(
  period: PaycheckPeriod,
  liquidCategories: Category[]
): number {
  return liquidCategories.reduce(
    (sum, c) => sum + getLiquidSpentForPeriod(period, c.id),
    0
  );
}

export function getTotalLiquidBudget(
  liquidCategories: Category[],
  frequency: AppState['settings']['payFrequency']
): number {
  return liquidCategories.reduce(
    (sum, c) => sum + getLiquidBudgetForCategory(c, frequency),
    0
  );
}

export function getLeftover(
  paycheckIncome: number,
  solidTotal: number,
  liquidSpent: number
): number {
  return paycheckIncome - solidTotal - liquidSpent;
}

export function getExtraCcPaydown(
  leftover: number,
  reserveTarget: number,
  mode: AppState['settings']['leftoverMode']
): number {
  if (mode === 'reserve_then_cc') {
    const reserveFirst = Math.min(leftover, reserveTarget);
    return Math.max(0, leftover - reserveFirst);
  }
  return Math.max(0, leftover);
}

export function getReserve(
  leftover: number,
  reserveTarget: number,
  mode: AppState['settings']['leftoverMode']
): number {
  if (mode === 'reserve_then_cc') {
    return Math.min(leftover, reserveTarget);
  }
  return 0;
}

export function hasAnyOverspend(
  period: PaycheckPeriod,
  liquidCategories: Category[],
  frequency: AppState['settings']['payFrequency']
): boolean {
  return liquidCategories.some((c) => {
    const budget = getLiquidBudgetForCategory(c, frequency);
    const spent = getLiquidSpentForPeriod(period, c.id);
    return spent > budget;
  });
}

export function isPaycheckGreen(
  period: PaycheckPeriod,
  reserve: number,
  liquidCategories: Category[],
  frequency: AppState['settings']['payFrequency']
): boolean {
  if (reserve < 0) return false;
  return !hasAnyOverspend(period, liquidCategories, frequency);
}
