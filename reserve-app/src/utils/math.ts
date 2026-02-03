import type { PayFrequency } from '../types';

export function monthlyToPerPaycheck(monthlyAmount: number, frequency: PayFrequency): number {
  switch (frequency) {
    case 'biweekly':
      return (monthlyAmount * 12) / 26;
    case 'weekly':
      return (monthlyAmount * 12) / 52;
    case 'semimonthly':
      return monthlyAmount / 2;
    case 'monthly':
      return monthlyAmount;
    default:
      return (monthlyAmount * 12) / 26;
  }
}

export function formatMoney(n: number): string {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0,
  }).format(n);
}

export function formatMoneyDecimals(n: number): string {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(n);
}
