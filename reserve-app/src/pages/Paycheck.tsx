import { useState } from 'react';
import { useStore } from '../hooks/useStore';
import {
  getSolidCategories,
  getLiquidCategories,
  getSolidState,
  setSolidPaid,
  closePaycheck,
  setCurrentPaycheckId,
} from '../store';
import {
  getSolidTotalForPeriod,
  getLiquidSpentForPeriod,
  getLiquidBudgetForCategory,
  getTotalLiquidSpent,
  getTotalLiquidBudget,
  getLeftover,
  getExtraCcPaydown,
  getReserve,
  hasAnyOverspend,
  isPaycheckGreen,
} from '../utils/paycheck';
import { monthlyToPerPaycheck } from '../utils/math';
import { formatMoney } from '../utils/math';
import AddSpendModal from '../components/AddSpendModal';
import AdjustBudgetModal from '../components/AdjustBudgetModal';
import TransferModal from '../components/TransferModal';

export default function Paycheck() {
  const state = useStore();
  const [addSpendCategory, setAddSpendCategory] = useState<string | null>(null);
  const [adjustCategory, setAdjustCategory] = useState<string | null>(null);
  const [transferFrom, setTransferFrom] = useState<string | null>(null);

  const period = state.paycheckPeriods.find((p) => p.id === state.currentPaycheckId);
  const settings = state.settings;
  const solidCats = getSolidCategories();
  const liquidCats = getLiquidCategories();

  if (!period) {
    return (
      <div className="text-slate-600">
        No current paycheck. Select a period or run seed demo.
      </div>
    );
  }

  const solidTotal = getSolidTotalForPeriod(period, state.categories, settings.payFrequency);
  const liquidSpent = getTotalLiquidSpent(period, liquidCats);
  const liquidBudget = getTotalLiquidBudget(liquidCats, settings.payFrequency);
  const leftover = getLeftover(settings.paycheckIncome, solidTotal, liquidSpent);
  const extraCc = getExtraCcPaydown(leftover, settings.reserveTargetPerPaycheck, settings.leftoverMode);
  const reserve = getReserve(leftover, settings.reserveTargetPerPaycheck, settings.leftoverMode);
  const isGreen = isPaycheckGreen(period, reserve, liquidCats, settings.payFrequency);
  const statusRed = reserve < 0 || hasAnyOverspend(period, liquidCats, settings.payFrequency);

  const handleClosePaycheck = () => {
    if (period.closed) return;
    const reserveMetTarget = reserve >= settings.reserveTargetPerPaycheck;
    closePaycheck(period.id, isGreen, reserveMetTarget);
  };

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-4">
          <h1 className="font-mono text-xl font-bold text-slate-800">
            Paycheck {period.startDate} – {period.endDate} (#{period.paycheckNumber}/2)
          </h1>
          <select
            value={state.currentPaycheckId ?? ''}
            onChange={(e) => setCurrentPaycheckId(e.target.value || null)}
            className="px-3 py-1.5 border border-slate-300 rounded-lg font-mono text-sm"
          >
            {state.paycheckPeriods
              .filter((p) => p.startDate.startsWith(String(new Date().getFullYear())))
              .map((p) => (
                <option key={p.id} value={p.id}>
                  {p.startDate} – {p.endDate} (#{p.paycheckNumber}/2)
                </option>
              ))}
          </select>
        </div>
        {!period.closed && (
          <button
            onClick={handleClosePaycheck}
            className={`px-4 py-2 rounded-lg font-semibold ${
              isGreen ? 'bg-emerald-600 text-white hover:bg-emerald-700' : 'bg-slate-300 text-slate-600'
            }`}
          >
            Close Paycheck
          </button>
        )}
        {period.closed && (
          <span className="px-4 py-2 bg-slate-200 rounded-lg font-medium text-slate-600">Closed</span>
        )}
      </div>

      <div className="bg-white rounded-xl border-2 border-slate-300 shadow-md overflow-hidden">
        <div className="grid grid-cols-1 lg:grid-cols-2 min-h-[400px]">
          <div className="border-b lg:border-b-0 lg:border-r border-slate-300 p-4 bg-slate-50/50">
            <h2 className="font-mono font-bold text-slate-800 mb-3 text-lg">LIQUID COST</h2>
            <ul className="space-y-3">
              {liquidCats.map((cat) => {
                const budget = getLiquidBudgetForCategory(cat, settings.payFrequency);
                const spent = getLiquidSpentForPeriod(period, cat.id);
                const remaining = budget - spent;
                const over = spent > budget;
                return (
                  <li
                    key={cat.id}
                    className="bg-white rounded-lg border border-slate-200 p-3 flex flex-wrap items-center justify-between gap-2"
                  >
                    <div className="flex-1 min-w-0">
                      <p className="font-mono font-medium text-slate-800 truncate">{cat.name}</p>
                      <p className="text-sm text-slate-600">
                        Budget {formatMoney(budget)} · Spent {formatMoney(spent)} · Remaining{' '}
                        <span className={remaining < 0 ? 'text-red-600 font-semibold' : ''}>
                          {formatMoney(remaining)}
                        </span>
                      </p>
                      <span
                        className={`inline-block mt-1 px-2 py-0.5 rounded text-xs font-medium ${
                          over ? 'bg-red-100 text-red-700' : 'bg-emerald-100 text-emerald-700'
                        }`}
                      >
                        {over ? 'OVER' : 'OK'}
                      </span>
                    </div>
                    <div className="flex gap-1 flex-shrink-0">
                      <button
                        onClick={() => setAddSpendCategory(cat.id)}
                        className="px-2 py-1 bg-emerald-600 text-white text-sm rounded hover:bg-emerald-700"
                      >
                        +Add
                      </button>
                      <button
                        onClick={() => setAdjustCategory(cat.id)}
                        className="px-2 py-1 bg-slate-200 text-slate-700 text-sm rounded hover:bg-slate-300"
                      >
                        Adjust
                      </button>
                      <button
                        onClick={() => setTransferFrom(cat.id)}
                        className="px-2 py-1 bg-violet-100 text-violet-700 text-sm rounded hover:bg-violet-200"
                      >
                        Transfer
                      </button>
                    </div>
                  </li>
                );
              })}
            </ul>
          </div>

          <div className="p-4 bg-slate-50/50">
            <h2 className="font-mono font-bold text-slate-800 mb-3 text-lg">SOLID COST</h2>
            <ul className="space-y-3">
              {solidCats.map((cat) => {
                const perPaycheck = monthlyToPerPaycheck(cat.monthlyAmount, settings.payFrequency);
                const solidState = getSolidState(period.id, cat.id);
                const paid = solidState?.paid ?? false;
                return (
                  <li
                    key={cat.id}
                    className="bg-white rounded-lg border border-slate-200 p-3 flex items-center justify-between"
                  >
                    <div>
                      <p className="font-mono font-medium text-slate-800">{cat.name}</p>
                      <p className="text-sm text-slate-600">{formatMoney(perPaycheck)} / paycheck</p>
                    </div>
                    <label className="flex items-center gap-2 cursor-pointer">
                      <input
                        type="checkbox"
                        checked={paid}
                        onChange={(e) => setSolidPaid(period.id, cat.id, e.target.checked)}
                        className="rounded border-slate-300"
                      />
                      <span className="text-sm font-medium text-slate-700">Paid</span>
                    </label>
                  </li>
                );
              })}
            </ul>
            <div className="mt-4 pt-4 border-t border-slate-200">
              <div className="flex justify-between font-mono text-slate-700">
                <span>Extra CC Paydown</span>
                <span>{formatMoney(extraCc)}</span>
              </div>
              <p className="text-xs text-slate-500 mt-1">
                {settings.leftoverMode === 'reserve_then_cc'
                  ? 'Reserve first, rest to CC'
                  : 'All leftover to CC'}
              </p>
            </div>
          </div>
        </div>

        <div className="bg-slate-100 border-t-2 border-slate-300 p-4 flex flex-wrap items-center justify-between gap-4">
          <div className="flex flex-wrap items-center gap-6">
            <div>
              <span className="text-slate-600 text-sm">Solid total</span>
              <p className="font-mono font-bold text-slate-900">{formatMoney(solidTotal)}</p>
            </div>
            <div>
              <span className="text-slate-600 text-sm">Liquid spent</span>
              <p className="font-mono font-bold text-slate-900">{formatMoney(liquidSpent)}</p>
            </div>
            <div>
              <span className="text-slate-600 text-sm">Reserve</span>
              <p
                className={`font-mono font-bold text-lg ${
                  reserve < 0 ? 'text-red-600' : 'text-emerald-600'
                }`}
              >
                {formatMoney(reserve)}
              </p>
            </div>
          </div>
          <div
            className={`px-6 py-2 rounded-full font-bold text-lg ${
              statusRed ? 'bg-red-100 text-red-700' : 'bg-emerald-100 text-emerald-700'
            }`}
          >
            {statusRed ? 'RED' : 'GREEN'}
          </div>
        </div>
      </div>

      {addSpendCategory && (
        <AddSpendModal
          period={period}
          categoryId={addSpendCategory}
          onClose={() => setAddSpendCategory(null)}
        />
      )}
      {adjustCategory && (
        <AdjustBudgetModal
          categoryId={adjustCategory}
          onClose={() => setAdjustCategory(null)}
        />
      )}
      {transferFrom && (
        <TransferModal
          fromCategoryId={transferFrom}
          period={period}
          onClose={() => setTransferFrom(null)}
        />
      )}
    </div>
  );
}
