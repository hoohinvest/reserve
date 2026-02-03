import type { Category, PaycheckPeriod } from '../types';
interface Props {
  reserve: number;
  reserveTarget: number;
  overspend: boolean;
  liquidCats: Category[];
  period: PaycheckPeriod;
}

export default function TipPanel({ reserve, reserveTarget, overspend }: Props) {
  const tips: string[] = [];

  if (overspend) {
    tips.push('Transfer budget from another liquid category to cover overspend.');
    tips.push('Reduce Misc or cap subscriptions (Cursor, ChatGPT, etc.) to stay in budget.');
  }
  if (reserve < reserveTarget && reserve >= 0) {
    tips.push('Consider reducing your highest discretionary categories to hit your reserve target.');
  }
  if (reserve < 0) {
    tips.push('You’re in the red. Pause non-essential spending and move budget from liquid categories if needed.');
  }

  if (tips.length === 0) {
    return (
      <div className="bg-slate-50 rounded-xl border border-slate-200 p-4">
        <p className="text-slate-600 text-sm font-medium">Tip</p>
        <p className="text-slate-700">You’re on track. Keep logging spending to close this paycheck in the green.</p>
      </div>
    );
  }

  return (
    <div className="bg-amber-50 rounded-xl border border-amber-200 p-4">
      <p className="text-amber-800 text-sm font-medium mb-2">Financial literacy tips</p>
      <ul className="list-disc list-inside text-amber-900 space-y-1">
        {tips.map((t, i) => (
          <li key={i}>{t}</li>
        ))}
      </ul>
    </div>
  );
}
