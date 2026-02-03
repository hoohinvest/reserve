import { useState } from 'react';
import { useStore } from '../hooks/useStore';
import { getSolidCategories, getLiquidCategories } from '../store';
import { getPaycheckPeriodsForYear } from '../utils/dates';
import {
  getSolidTotalForPeriod,
  getLiquidSpentForPeriod,
  getTotalLiquidSpent,
  getLeftover,
  getExtraCcPaydown,
  getReserve,
} from '../utils/paycheck';
import { formatMoney } from '../utils/math';
import { getMonthName } from '../utils/dates';

type DrillView = 'annual' | 'category' | 'month' | 'paycheck';

export default function Macro() {
  const state = useStore();
  const [drillCategoryId, setDrillCategoryId] = useState<string | null>(null);
  const [drillMonth, setDrillMonth] = useState<number | null>(null);
  const [drillPeriodId, setDrillPeriodId] = useState<string | null>(null);

  const year = new Date().getFullYear();
  const frequency = state.settings.payFrequency;
  const periodCount = getPaycheckPeriodsForYear(year, frequency).length;
  const storedPeriods = state.paycheckPeriods.filter((p) => p.startDate.startsWith(String(year)));
  const solidCats = getSolidCategories();
  const liquidCats = getLiquidCategories();

  const annualIncome = state.settings.paycheckIncome * periodCount;
  let annualSolid = 0;
  let annualLiquidSpent = 0;
  let annualExtraCc = 0;
  let annualReserve = 0;

  storedPeriods.forEach((p) => {
    const solidTotal = getSolidTotalForPeriod(p, state.categories, frequency);
    const liquidSpent = getTotalLiquidSpent(p, liquidCats);
    const leftover = getLeftover(state.settings.paycheckIncome, solidTotal, liquidSpent);
    annualSolid += solidTotal;
    annualLiquidSpent += liquidSpent;
    annualExtraCc += getExtraCcPaydown(leftover, state.settings.reserveTargetPerPaycheck, state.settings.leftoverMode);
    annualReserve += getReserve(leftover, state.settings.reserveTargetPerPaycheck, state.settings.leftoverMode);
  });

  const view: DrillView = drillPeriodId ? 'paycheck' : drillMonth !== null ? 'month' : drillCategoryId ? 'category' : 'annual';

  const handleCategoryClick = (categoryId: string) => {
    setDrillCategoryId(categoryId);
    setDrillMonth(null);
    setDrillPeriodId(null);
  };

  const handleMonthClick = (monthIndex: number) => {
    setDrillMonth(monthIndex);
    setDrillPeriodId(null);
  };

  const handlePaycheckClick = (periodId: string) => {
    setDrillPeriodId(periodId);
  };

  const handleBack = () => {
    if (drillPeriodId) setDrillPeriodId(null);
    else if (drillMonth !== null) setDrillMonth(null);
    else if (drillCategoryId) setDrillCategoryId(null);
  };

  if (view === 'paycheck' && drillPeriodId) {
    const period = storedPeriods.find((p) => p.id === drillPeriodId);
    if (!period) return null;
    const solidTotal = getSolidTotalForPeriod(period, state.categories, frequency);
    const liquidSpent = getTotalLiquidSpent(period, liquidCats);
    const leftover = getLeftover(state.settings.paycheckIncome, solidTotal, liquidSpent);
    const extraCc = getExtraCcPaydown(leftover, state.settings.reserveTargetPerPaycheck, state.settings.leftoverMode);
    const reserve = getReserve(leftover, state.settings.reserveTargetPerPaycheck, state.settings.leftoverMode);
    return (
      <div className="space-y-4">
        <button onClick={handleBack} className="text-slate-600 hover:text-slate-900 font-medium">
          ← Back
        </button>
        <div className="bg-white rounded-xl border border-slate-200 p-4">
          <h2 className="font-mono font-bold text-slate-800 mb-2">
            Paycheck {period.startDate} – {period.endDate} (#{period.paycheckNumber}/2)
          </h2>
          <div className="space-y-1 font-mono text-slate-700">
            <p>Income: {formatMoney(state.settings.paycheckIncome)}</p>
            <p>Solid: {formatMoney(solidTotal)}</p>
            <p>Liquid spent: {formatMoney(liquidSpent)}</p>
            <p>Extra CC: {formatMoney(extraCc)}</p>
            <p>Reserve: {formatMoney(reserve)}</p>
          </div>
        </div>
      </div>
    );
  }

  if (view === 'month' && drillMonth !== null) {
    const monthPeriods = storedPeriods.filter((p) => {
      const m = parseInt(p.startDate.slice(5, 7), 10) - 1;
      return m === drillMonth;
    });
    return (
      <div className="space-y-4">
        <button onClick={handleBack} className="text-slate-600 hover:text-slate-900 font-medium">
          ← Back
        </button>
        <h2 className="font-mono font-bold text-slate-800">{getMonthName(drillMonth)} {year}</h2>
        <ul className="space-y-2">
          {monthPeriods.map((p) => (
            <li key={p.id}>
              <button
                onClick={() => handlePaycheckClick(p.id)}
                className="w-full text-left bg-white rounded-lg border border-slate-200 p-3 hover:bg-slate-50 font-mono"
              >
                {p.startDate} – {p.endDate} (#{p.paycheckNumber}/2)
              </button>
            </li>
          ))}
        </ul>
      </div>
    );
  }

  if (view === 'category' && drillCategoryId) {
    const cat = state.categories.find((c) => c.id === drillCategoryId);
    const months: number[] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
    return (
      <div className="space-y-4">
        <button onClick={handleBack} className="text-slate-600 hover:text-slate-900 font-medium">
          ← Back
        </button>
        <h2 className="font-mono font-bold text-slate-800">{cat?.name ?? 'Category'}</h2>
        <p className="text-slate-600 text-sm">Click a month to see paychecks.</p>
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
          {months.map((m) => (
            <button
              key={m}
              onClick={() => handleMonthClick(m)}
              className="bg-white rounded-lg border border-slate-200 p-3 hover:bg-slate-50 font-mono text-sm"
            >
              {getMonthName(m)}
            </button>
          ))}
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <h1 className="font-mono text-xl font-bold text-slate-800">Annual view · {year}</h1>

      <div className="bg-white rounded-xl border-2 border-slate-200 p-6">
        <h2 className="font-mono font-bold text-slate-800 mb-4">Waterfall</h2>
        <div className="space-y-2 font-mono">
          <div className="flex justify-between py-2 border-b border-slate-100">
            <span>Income</span>
            <span className="text-emerald-600 font-semibold">{formatMoney(annualIncome)}</span>
          </div>
          <div className="flex justify-between py-2 border-b border-slate-100">
            <span>→ Solid</span>
            <span className="text-red-600">−{formatMoney(annualSolid)}</span>
          </div>
          <div className="flex justify-between py-2 border-b border-slate-100">
            <span>→ Liquid (spent)</span>
            <span className="text-red-600">−{formatMoney(annualLiquidSpent)}</span>
          </div>
          <div className="flex justify-between py-2 border-b border-slate-100">
            <span>→ Extra CC</span>
            <span className="text-red-600">−{formatMoney(annualExtraCc)}</span>
          </div>
          <div className="flex justify-between py-2 border-b border-slate-100">
            <span>→ Reserve</span>
            <span className={annualReserve >= 0 ? 'text-emerald-600 font-semibold' : 'text-red-600'}>
              {formatMoney(annualReserve)}
            </span>
          </div>
        </div>
      </div>

      <div className="bg-white rounded-xl border border-slate-200 p-4">
        <h2 className="font-mono font-bold text-slate-800 mb-3">Totals by category (click to drill down)</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <p className="text-slate-600 text-sm font-medium mb-2">Solid (annual budget)</p>
            <ul className="space-y-1">
              {solidCats.map((c) => {
                const annual = c.monthlyAmount * 12;
                return (
                  <li key={c.id}>
                    <button
                      onClick={() => handleCategoryClick(c.id)}
                      className="w-full flex justify-between font-mono text-slate-700 hover:bg-slate-50 rounded px-2 py-1 -mx-2"
                    >
                      <span>{c.name}</span>
                      <span>{formatMoney(annual)}</span>
                    </button>
                  </li>
                );
              })}
            </ul>
          </div>
          <div>
            <p className="text-slate-600 text-sm font-medium mb-2">Liquid (spent YTD)</p>
            <ul className="space-y-1">
              {liquidCats.map((c) => {
                let spent = 0;
                storedPeriods.forEach((p) => {
                  spent += getLiquidSpentForPeriod(p, c.id);
                });
                return (
                  <li key={c.id}>
                    <button
                      onClick={() => handleCategoryClick(c.id)}
                      className="w-full flex justify-between font-mono text-slate-700 hover:bg-slate-50 rounded px-2 py-1 -mx-2"
                    >
                      <span>{c.name}</span>
                      <span>{formatMoney(spent)}</span>
                    </button>
                  </li>
                );
              })}
            </ul>
          </div>
        </div>
      </div>
    </div>
  );
}
