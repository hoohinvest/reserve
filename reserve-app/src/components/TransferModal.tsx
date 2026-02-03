import { useState } from 'react';
import type { PaycheckPeriod } from '../types';
import { getLiquidCategories, addTransfer } from '../store';

interface Props {
  fromCategoryId: string;
  period: PaycheckPeriod;
  onClose: () => void;
}

export default function TransferModal({ fromCategoryId, onClose }: Props) {
  const liquidCats = getLiquidCategories();
  const fromCat = liquidCats.find((c) => c.id === fromCategoryId);
  const toCats = liquidCats.filter((c) => c.id !== fromCategoryId);
  const [toCategoryId, setToCategoryId] = useState(toCats[0]?.id ?? '');
  const [amount, setAmount] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const amt = parseFloat(amount);
    if (!toCategoryId || isNaN(amt) || amt <= 0) return;
    addTransfer(fromCategoryId, toCategoryId, amt);
    setAmount('');
    onClose();
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50" onClick={onClose}>
      <div
        className="bg-white rounded-xl shadow-xl border border-slate-200 p-6 w-full max-w-md"
        onClick={(e) => e.stopPropagation()}
      >
        <h2 className="font-mono text-lg font-bold text-slate-800 mb-4">
          Transfer budget · From {fromCat?.name ?? 'Category'}
        </h2>
        <p className="text-sm text-slate-600 mb-4">
          Move monthly budget from this category to another. Both category budgets are updated.
        </p>
        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">To category</label>
            <select
              value={toCategoryId}
              onChange={(e) => setToCategoryId(e.target.value)}
              className="w-full px-3 py-2 border border-slate-300 rounded-lg font-mono"
            >
              {toCats.map((c) => (
                <option key={c.id} value={c.id}>{c.name}</option>
              ))}
            </select>
          </div>
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Amount ($)</label>
            <input
              type="number"
              min="0"
              step="0.01"
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
              placeholder="0"
              className="w-full px-3 py-2 border border-slate-300 rounded-lg font-mono"
              required
            />
          </div>
          <div className="flex gap-2 justify-end">
            <button type="button" onClick={onClose} className="px-4 py-2 text-slate-600 hover:bg-slate-100 rounded-lg">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 bg-violet-600 text-white rounded-lg font-medium hover:bg-violet-700">
              Transfer
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
