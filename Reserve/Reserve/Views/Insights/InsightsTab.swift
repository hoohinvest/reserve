//
//  InsightsTab.swift
//  Reserve
//

import SwiftUI
import SwiftData
import Charts

struct InsightsTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PlanItem.sortOrder) private var planItems: [PlanItem]
    @Query private var settingsList: [AppSettings]
    @Query private var adjustments: [BudgetAdjustment]
    @Query private var transfers: [Transfer]
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]

    @AppStorage("selectedPeriodKey") private var selectedPeriodKey: String = ""

    private var settings: AppSettings? { settingsList.first }
    private let periodService = PeriodService()
    private let budgetService = BudgetService()

    private func ensurePeriodSelected() {
        guard selectedPeriodKey.isEmpty, let s = settings else { return }
        selectedPeriodKey = periodService.currentPeriodKey(viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
    }

    private var periodInfo: PeriodInfo? {
        guard let s = settings else { return nil }
        return periodService.periodInfo(for: selectedPeriodKey, viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
    }

    private var categoryRows: [CategoryBudgetRow] {
        guard let s = settings, let info = periodInfo else { return [] }
        return budgetService.categoryBudgets(
            periodKey: selectedPeriodKey,
            periodInfo: info,
            payFrequency: s.payFrequency,
            planItems: planItems,
            adjustments: adjustments,
            transfers: transfers,
            transactions: transactions
        )
    }

    private var reserveAmount: Decimal {
        guard let s = settings, let info = periodInfo else { return 0 }
        let income = budgetService.periodIncome(monthlyIncome: s.monthlyIncome, payFrequency: s.payFrequency, periodInfo: info)
        let total = budgetService.totalPlanned(rows: categoryRows)
        return budgetService.reserve(periodIncome: income, totalPlanned: total)
    }

    private var isStatusRed: Bool {
        reserveAmount < 0 || budgetService.hasLiquidOverspend(rows: categoryRows)
    }

    private var overspentCategories: [CategoryBudgetRow] {
        categoryRows.filter { $0.bucketType == .liquid && $0.isOverSpent }
    }

    private var liquidCategories: [CategoryBudgetRow] {
        categoryRows.filter { $0.bucketType == .liquid }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    periodSelector
                    statusExplanation
                    if isStatusRed {
                        rebalanceSection
                    }
                    spendByCategoryChart
                    reserveTrendSection
                }
                .padding()
            }
            .background(Color.reserveBackground)
            .navigationTitle("Insights")
            .onAppear { ensurePeriodSelected() }
        }
    }

    private var periodSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Period")
                .font(.subheadline)
                .foregroundStyle(Color.reserveSecondary)
            if let s = settings {
                let periods = periodService.periodsForSelector(viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(periods) { p in
                            Button {
                                selectedPeriodKey = p.key
                            } label: {
                                Text(p.label)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selectedPeriodKey == p.key ? Color.reservePrimary : Color.reserveCardBackground)
                                    .foregroundStyle(selectedPeriodKey == p.key ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
        }
        .reserveCard()
    }

    private var statusExplanation: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Why status is \(isStatusRed ? "RED" : "GREEN")")
                .font(.headline)
            if isStatusRed {
                if reserveAmount < 0 {
                    Text("Reserve is negative (\(currency(reserveAmount))). You've allocated or spent more than your period income.")
                        .font(.subheadline)
                        .foregroundStyle(Color.reserveSecondary)
                }
                if !overspentCategories.isEmpty {
                    Text("Categories over budget:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    ForEach(overspentCategories) { row in
                        HStack {
                            Text(row.name)
                            Spacer()
                            Text("Spent \(currency(row.spent)) / \(currency(row.effectiveBudget))")
                                .foregroundStyle(Color.reserveRed)
                        }
                        .font(.subheadline)
                    }
                }
            } else {
                Text("All liquid categories are within budget and reserve is non‑negative.")
                    .font(.subheadline)
                    .foregroundStyle(Color.reserveSecondary)
            }
        }
        .reserveCard()
    }

    private var rebalanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Rebalance suggestions")
                .font(.headline)
            Text("Transfer budget from liquid categories with surplus to those over budget.")
                .font(.subheadline)
                .foregroundStyle(Color.reserveSecondary)
            let withSurplus = liquidCategories.filter { $0.remaining > 0 }
            let over = overspentCategories
            if withSurplus.isEmpty || over.isEmpty {
                Text("Use Plan tab to adjust category budgets or record transfers between liquid categories.")
                    .font(.caption)
                    .foregroundStyle(Color.reserveSecondary)
            } else {
                Text("• Consider moving budget from: \(withSurplus.map(\.name).joined(separator: ", "))")
                    .font(.subheadline)
                Text("• To cover overspend in: \(over.map(\.name).joined(separator: ", "))")
                    .font(.subheadline)
            }
        }
        .reserveCard()
    }

    private var spendByCategoryChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Spend by category")
                .font(.headline)
            let spentRows = categoryRows.filter { $0.spent > 0 }
            if spentRows.isEmpty {
                Text("No spending in this period")
                    .font(.subheadline)
                    .foregroundStyle(Color.reserveSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 16)
            } else {
                Chart(spentRows) { row in
                    SectorMark(
                        angle: .value("Spent", NSDecimalNumber(decimal: row.spent).doubleValue),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(by: .value("Category", row.name))
                }
                .frame(height: 200)
            }
        }
        .reserveCard()
    }

    private var reserveTrendSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Reserve this period")
                .font(.headline)
            Text(currency(reserveAmount))
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(reserveAmount >= 0 ? Color.reservePrimary : Color.reserveRed)
        }
        .reserveCard()
    }

    private func currency(_ value: Decimal) -> String {
        let n = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: n) ?? "$0.00"
    }
}
