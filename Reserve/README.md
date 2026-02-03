# Reserve – iOS Budget App

A SwiftUI fintech MVP for budgeting with Paycheck / Week / Month views, plan items (Solid, Liquid, Subscriptions), and local SwiftData persistence.

## Requirements

- Xcode 15+
- iOS 17+ (SwiftData, Swift Charts)
- No bank connections (manual entry only)

## Setup in Xcode

1. **Create a new project**
   - File → New → Project
   - Choose **iOS → App**
   - Product Name: **Reserve**
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Uncheck “Include Tests” and “Use Core Data”
   - Create the project

2. **Replace default files**
   - Delete the default `ContentView.swift` and `ReserveApp.swift` (or leave and replace their contents with the ones in this repo).

3. **Add the project source**
   - In the Project Navigator, right‑click the **Reserve** group (the one that has the app target) → **Add Files to "Reserve"...**
   - Select the **Reserve** folder (the one that contains `ReserveApp.swift`, `ContentView.swift`, `Models/`, `Views/`, etc.).
   - Check **Copy items if needed** and **Create groups**.
   - Ensure the **Reserve** target is checked.
   - Click **Add**.

4. **Wire the app entry point**
   - If you deleted the default app file: ensure `ReserveApp.swift` is in the target and contains the `@main` struct.
   - If you kept the default file: copy the content from this repo’s `ReserveApp.swift` into it.

5. **Build and run**
   - Select an iOS 17+ simulator or device.
   - Build (⌘B) and run (⌘R).

## Features

- **TabView**: Overview, Plan, Spend, Insights.
- **Overview**: Reserve card (computed), status pill (GREEN/RED), period selector, pay frequency in Settings, Due Soon list, Quick Add Spend.
- **Plan**: Solid Costs, Liquid Costs, Subscriptions (collapsed row → sheet). Row: name, due date badge, period budget, paid toggle. Edit: name, monthly amount, bucket type, due date. Budget adjustment and transfers between liquid categories.
- **Spend**: Transactions for selected period, Add Transaction (amount, category, date, note, merchant).
- **Insights**: Why status is red (overspend / negative reserve), rebalance suggestions, spend‑by‑category chart (Swift Charts), reserve for period.
- **Settings** (sheet): Monthly income, pay frequency (Weekly / Biweekly / Monthly), payday start, period view (Paycheck / Week / Month).

## Business logic

- **Period budgets**: Biweekly = monthly × 12/26, Weekly = monthly × 12/52, Monthly = monthly.
- **Periods**: Paycheck = biweekly from payday start; Week = Mon–Sun; Month = calendar month.
- **Due dates**: Day‑of‑month; “Due in period” if in range; “Past Due” if unpaid and past in current month.
- **Status RED**: Reserve < 0 or any liquid category over budget.

## Seed data

On first launch (empty store), the app seeds:

- **Solid**: Rent, Internet, Utilities, Student Loans, Medical Debt, Phone  
- **Liquid**: Food/Groceries, Gas, Misc  
- **Subscriptions**: Cursor, ChatGPT, Apple Music, iCloud Storage, Opus Clips  

Default settings: Biweekly pay, Paycheck view, one App Settings record.

## Project layout

```
Reserve/
├── ReserveApp.swift
├── ContentView.swift
├── SeedData.swift
├── Models/
│   ├── PlanItem.swift
│   ├── Transaction.swift
│   ├── BudgetAdjustment.swift
│   ├── Transfer.swift
│   ├── AppSettings.swift
│   └── PeriodPaid.swift
├── Services/
│   ├── PeriodService.swift
│   └── BudgetService.swift
├── Theme/
│   └── Theme.swift
└── Views/
    ├── Overview/
    │   └── OverviewTab.swift
    ├── Plan/
    │   ├── PlanTab.swift
    │   ├── SubscriptionsSheet.swift
    │   ├── EditPlanItemSheet.swift
    │   ├── BudgetAdjustmentSheet.swift
    │   └── TransferSheet.swift
    ├── Settings/
    │   └── SettingsSheet.swift
    ├── Spend/
    │   ├── SpendTab.swift
    │   └── AddTransactionSheet.swift
    └── Insights/
        └── InsightsTab.swift
```
