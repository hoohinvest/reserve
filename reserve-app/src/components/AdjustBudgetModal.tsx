import { useState } from 'react';
import { useStore } from '../hooks/useStore';
import { updateCategoryMonthlyAmount } from '../store';

interface Props {
  categoryId: string;
  onClose: () => void;
}

export default function AdjustBudgetModal({ categoryId, onClose }: Props) {
  const state = useStore();
  const cat = state.categories.find((c) => c.id === categoryId);
  const [monthlyAmount, setMonthlyAmount] = useState(cat ? String(cat.monthlyAmount) : '');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const amt = parseFloat(monthlyAmount);
    if (isNaN(amt) || amt < 0) return;
    updateCategoryMonthlyAmount(categoryId, amt);
    onClose();
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50" onClick={onClose}>
      <div
        className="bg-white rounded-xl shadow-xl border border-slate-200 p-6 w-full max-w-md"
        onClick={(e) => e.stopPropagation()}
      >
        <h2 className="font-mono text-lg font-bold text-slate-800 mb-4">
          Adjust budget · {cat?.name ?? 'Category'}
        </h2>
        <p className="text-sm text-slate-600 mb-4">Enter monthly amount. Per-paycheck is computed from your pay frequency.</p>
        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Monthly amount ($)</label>
            <input
              type="number"
              min="0"
              step="1"
              value={monthlyAmount}
              onChange={(e) => setMonthlyAmount(e.target.value)}
              placeholder="0"
              className="w-full px-3 py-2 border border-slate-300 rounded-lg font-mono"
              required
            />
          </div>
          <div className="flex gap-2 justify-end">
            <button type="button" onClick={onClose} className="px-4 py-2 text-slate-600 hover:bg-slate-100 rounded-lg">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 bg-emerald-600 text-white rounded-lg font-medium hover:bg-emerald-700">
              Save
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
