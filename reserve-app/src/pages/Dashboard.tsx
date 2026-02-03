import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useStore } from '../hooks/useStore';
import {
  getSolidTotalForPeriod,
  getTotalLiquidSpent,
  getTotalLiquidBudget,
  getLeftover,
  getExtraCcPaydown,
  getReserve,
  hasAnyOverspend,
  isPaycheckGreen,
} from '../utils/paycheck';
import { getSolidCategories, getLiquidCategories } from '../store';
import { formatMoney } from '../utils/math';
import QuickAddExpenseModal from '../components/QuickAddExpenseModal';
import TipPanel from '../components/TipPanel';

export default function Dashboard() {
  const state = useStore();
  const navigate = useNavigate();
  const [showQuickAdd, setShowQuickAdd] = useState(false);

  const period = state.paycheckPeriods.find((p) => p.id === state.currentPaycheckId);
  const settings = state.settings;
  const solidCats = getSolidCategories();
  const liquidCats = getLiquidCategories();

  if (!period) {
    return (
      <div className="text-slate-600">
        No current paycheck period. Go to Paycheck to select one.
      </div>
    );
  }

  const solidTotal = getSolidTotalForPeriod(period, state.categories, settings.payFrequency);
  const liquidSpent = getTotalLiquidSpent(period, liquidCats);
  const liquidBudget = getTotalLiquidBudget(liquidCats, settings.payFrequency);
  const leftover = getLeftover(settings.paycheckIncome, solidTotal, liquidSpent);
  const extraCc = getExtraCcPaydown(leftover, settings.reserveTargetPerPaycheck, settings.leftoverMode);
  const reserve = getReserve(leftover, settings.reserveTargetPerPaycheck, settings.leftoverMode);
  const overspend = hasAnyOverspend(period, liquidCats, settings.payFrequency);
  const isGreen = isPaycheckGreen(period, reserve, liquidCats, settings.payFrequency);
  const statusRed = overspend || reserve < 0;

  const dateRange = `${period.startDate} – ${period.endDate}`;

  return (
    <div className="space-y-6">
      <header className="bg-white rounded-xl border border-slate-200 p-4 shadow-sm">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <p className="text-slate-600 text-sm">Paycheck amount</p>
            <p className="font-mono text-xl font-bold text-slate-900">{formatMoney(settings.paycheckIncome)}</p>
          </div>
          <div>
            <p className="text-slate-600 text-sm">Paycheck #</p>
            <p className="font-mono text-xl font-bold text-slate-900">{period.paycheckNumber}/2</p>
          </div>
          <div>
            <p className="text-slate-600 text-sm">Current period</p>
            <p className="font-mono text-slate-900">{dateRange}</p>
          </div>
        </div>
      </header>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div className="bg-white rounded-xl border-2 border-slate-200 p-6 shadow-sm">
          <p className="text-slate-600 text-sm uppercase tracking-wide mb-1">Reserve</p>
          <p className={`font-mono text-3xl font-bold ${reserve < 0 ? 'text-red-600' : 'text-emerald-600'}`}>
            {formatMoney(reserve)} <span className="text-lg font-normal text-slate-500">/ paycheck</span>
          </p>
        </div>
        <div className="flex flex-col justify-center gap-4">
          <div className="flex items-center gap-3">
            <span className="text-slate-600">Status</span>
            <span
              className={`px-4 py-1.5 rounded-full font-semibold ${
                statusRed ? 'bg-red-100 text-red-700' : 'bg-emerald-100 text-emerald-700'
              }`}
            >
              {statusRed ? 'RED' : 'GREEN'}
            </span>
          </div>
          <button
            onClick={() => setShowQuickAdd(true)}
            className="px-4 py-2 bg-slate-800 text-white rounded-lg font-medium hover:bg-slate-700"
          >
            Quick Add Expense
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="bg-amber-50 rounded-xl border border-amber-200 p-4">
          <p className="text-amber-800 text-sm font-medium">Streak</p>
          <p className="font-mono text-2xl font-bold text-amber-900">{state.gamification.streak}</p>
          <p className="text-amber-700 text-xs">Green paychecks in a row</p>
        </div>
        <div className="bg-violet-50 rounded-xl border border-violet-200 p-4">
          <p className="text-violet-800 text-sm font-medium">XP</p>
          <p className="font-mono text-2xl font-bold text-violet-900">{state.gamification.xp}</p>
          <p className="text-violet-700 text-xs">+1 per transaction, +10 per green close</p>
        </div>
      </div>

      {state.gamification.badges.length > 0 && (
        <div className="bg-white rounded-xl border border-slate-200 p-4">
          <p className="text-slate-600 text-sm font-medium mb-2">Badges</p>
          <div className="flex flex-wrap gap-2">
            {state.gamification.badges.map((b) => (
              <span key={b} className="px-3 py-1 bg-slate-100 rounded-full text-sm font-mono">
                {b.replace(/_/g, ' ')}
              </span>
            ))}
          </div>
        </div>
      )}

      <TipPanel
        reserve={reserve}
        reserveTarget={settings.reserveTargetPerPaycheck}
        overspend={overspend}
        liquidCats={liquidCats}
        period={period}
      />

      <div className="flex gap-4">
        <button
          onClick={() => navigate('/paycheck')}
          className="px-4 py-2 bg-emerald-600 text-white rounded-lg font-medium hover:bg-emerald-700"
        >
          Open Paycheck
        </button>
      </div>

      {showQuickAdd && (
        <QuickAddExpenseModal
          period={period}
          onClose={() => setShowQuickAdd(false)}
        />
      )}
    </div>
  );
}
