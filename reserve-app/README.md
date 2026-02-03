# Reserve

A **paycheck-first, gamified budgeting MVP** — budget by paycheck with SOLID COST (fixed) and LIQUID COST (variable), track Reserve, and stay GREEN.

## Tech

- **React 18** + **TypeScript** + **Tailwind CSS**
- **Vite** for build and dev
- **React Router** for routes
- **localStorage** only (no backend)

## Run

**You need Node.js installed.** If you don’t have it:

1. Download and install from [https://nodejs.org](https://nodejs.org) (LTS).
2. Restart your terminal (or Cursor) after installing.

Then in a terminal:

```bash
cd C:\Users\jonah\reserve-app
npm install
npm run dev
```

The app will open in your browser at **http://localhost:5173**. If it doesn’t, open that URL yourself.

If you see “localhost cannot be reached”, the dev server isn’t running—usually because Node.js isn’t installed or the terminal was opened before installing it. Install Node, close and reopen the terminal, then run the commands above again.

## Routes

| Route | Description |
|-------|-------------|
| `/onboarding` | Set pay frequency, income, reserve target, leftover mode |
| `/dashboard` | Reserve badge, status (GREEN/RED), Quick Add Expense, streak/XP, tips |
| `/paycheck` | Whiteboard: LIQUID (left) + SOLID (right), totals, reserve, Close Paycheck |
| `/macro` | Annual waterfall + category totals; drill down to month → paycheck |

## Concepts

- **Paycheck**: Budget by pay period (biweekly default).
- **SOLID COST**: Fixed obligations (rent, utilities, etc.).
- **LIQUID COST**: Variable spending (food, gas, subscriptions).
- **Reserve**: Money left after solid, liquid spent, and extra CC paydown (by mode).
- **Status**: GREEN if within budgets and reserve ≥ 0; any overspend or negative reserve → RED.
- **Gamification**: XP per transaction, +10 XP for green Close Paycheck, streak, badges.

## Demo

On `/onboarding`, click **Try with demo data** to load seeded categories and sample spends, then explore Dashboard and Paycheck.
