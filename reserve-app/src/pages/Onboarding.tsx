import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { PayFrequency, LeftoverMode } from '../types';
import { completeOnboarding, seedDemoData } from '../store';

const FREQUENCIES: { value: PayFrequency; label: string }[] = [
  { value: 'biweekly', label: 'Biweekly (default)' },
  { value: 'weekly', label: 'Weekly' },
  { value: 'semimonthly', label: 'Semimonthly' },
  { value: 'monthly', label: 'Monthly' },
];

const MODES: { value: LeftoverMode; label: string }[] = [
  { value: 'cc_then_reserve', label: 'Extra CC Paydown → then Reserve' },
  { value: 'reserve_then_cc', label: 'Reserve → then Extra CC Paydown' },
];

export default function Onboarding() {
  const navigate = useNavigate();
  const [payFrequency, setPayFrequency] = useState<PayFrequency>('biweekly');
  const [income, setIncome] = useState('');
  const [reserveTarget, setReserveTarget] = useState('');
  const [leftoverMode, setLeftoverMode] = useState<LeftoverMode>('reserve_then_cc');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const incomeNum = parseFloat(income) || 0;
    const reserveNum = parseFloat(reserveTarget) || 0;
    completeOnboarding({
      payFrequency,
      paycheckIncome: incomeNum,
      reserveTargetPerPaycheck: reserveNum,
      leftoverMode,
    });
    navigate('/dashboard');
  };

  return (
    <div className="min-h-screen bg-slate-100 flex items-center justify-center p-4">
      <div className="bg-white rounded-2xl shadow-lg border border-slate-200 max-w-md w-full p-8">
        <h1 className="font-mono text-2xl font-bold text-slate-800 mb-2">Reserve</h1>
        <p className="text-slate-600 mb-8">Set up your paycheck-first budget.</p>

        <div className="mb-6">
          <button
            type="button"
            onClick={() => {
              seedDemoData();
              navigate('/dashboard');
            }}
            className="text-sm text-emerald-600 hover:text-emerald-700 font-medium"
          >
            Try with demo data →
          </button>
        </div>

        <form onSubmit={handleSubmit} className="space-y-6">
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-2">Pay frequency</label>
            <select
              value={payFrequency}
              onChange={(e) => setPayFrequency(e.target.value as PayFrequency)}
              className="w-full px-4 py-2 border border-slate-300 rounded-lg font-mono focus:ring-2 focus:ring-emerald-500 focus:border-emerald-500"
            >
              {FREQUENCIES.map((f) => (
                <option key={f.value} value={f.value}>{f.label}</option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium text-slate-700 mb-2">Paycheck income ($)</label>
            <input
              type="number"
              min="0"
              step="1"
              value={income}
              onChange={(e) => setIncome(e.target.value)}
              placeholder="2600"
              className="w-full px-4 py-2 border border-slate-300 rounded-lg font-mono focus:ring-2 focus:ring-emerald-500 focus:border-emerald-500"
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-slate-700 mb-2">Reserve target per paycheck ($)</label>
            <input
              type="number"
              min="0"
              step="1"
              value={reserveTarget}
              onChange={(e) => setReserveTarget(e.target.value)}
              placeholder="0"
              className="w-full px-4 py-2 border border-slate-300 rounded-lg font-mono focus:ring-2 focus:ring-emerald-500 focus:border-emerald-500"
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-slate-700 mb-2">Leftover goes to</label>
            <select
              value={leftoverMode}
              onChange={(e) => setLeftoverMode(e.target.value as LeftoverMode)}
              className="w-full px-4 py-2 border border-slate-300 rounded-lg font-mono focus:ring-2 focus:ring-emerald-500 focus:border-emerald-500"
            >
              {MODES.map((m) => (
                <option key={m.value} value={m.value}>{m.label}</option>
              ))}
            </select>
          </div>

          <button
            type="submit"
            className="w-full py-3 bg-emerald-600 text-white font-semibold rounded-lg hover:bg-emerald-700 focus:ring-2 focus:ring-emerald-500 focus:ring-offset-2"
          >
            Start budgeting
          </button>
        </form>
      </div>
    </div>
  );
}
