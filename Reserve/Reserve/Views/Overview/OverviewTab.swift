//
//  OverviewTab.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct OverviewTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PlanItem.sortOrder) private var planItems: [PlanItem]
    @Query private var settingsList: [AppSettings]
    @Query private var adjustments: [BudgetAdjustment]
    @Query private var transfers: [Transfer]
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @Query private var periodPaidList: [PeriodPaid]

    @AppStorage("selectedPeriodKey") private var selectedPeriodKey: String = ""
    @State private var showSettings = false
    @State private var showQuickAddSpend = false

    private var settings: AppSettings? { settingsList.first }
    private let periodService = PeriodService()
    private let budgetService = BudgetService()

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

    private var dueSoon: [DueSoonItem] {
        guard let s = settings, let info = periodInfo else { return [] }
        return budgetService.dueSoonItems(
            periodInfo: info,
            planItems: planItems,
            periodPaid: periodPaidList,
            payFrequency: s.payFrequency
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    reserveCard
                    statusPill
                    periodSelector
                    dueSoonSection
                }
                .padding()
            }
            .background(Color.reserveBackground)
            .navigationTitle("Overview")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .onAppear { ensurePeriodSelected() }
            .sheet(isPresented: $showSettings) { settingsSheet }
            .sheet(isPresented: $showQuickAddSpend) { quickAddSpendSheet }
        }
    }

    private var reserveCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Reserve")
                .font(.subheadline)
                .foregroundStyle(Color.reserveSecondary)
            Text(currency(reserveAmount))
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(reserveAmount >= 0 ? Color.reservePrimary : Color.reserveRed)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .reserveCard()
    }

    private var statusPill: some View {
        HStack {
            Circle()
                .fill(isStatusRed ? Color.reserveRed : Color.reserveGreen)
                .frame(width: 10, height: 10)
            Text(isStatusRed ? "RED" : "GREEN")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(isStatusRed ? Color.reserveRed : Color.reserveGreen)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background((isStatusRed ? Color.reserveRed : Color.reserveGreen).opacity(0.15))
        .clipShape(Capsule())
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

    private var dueSoonSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Due Soon")
                    .font(.headline)
                Spacer()
                Button { showQuickAddSpend = true } label: {
                    Label("Quick Add Spend", systemImage: "plus.circle.fill")
                        .font(.subheadline)
                }
                .foregroundStyle(Color.reservePrimary)
            }
            if dueSoon.isEmpty {
                Text("Nothing due in this period")
                    .font(.subheadline)
                    .foregroundStyle(Color.reserveSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            } else {
                ForEach(dueSoon) { item in
                    dueSoonRow(item)
                }
            }
        }
        .reserveCard()
    }

    private func dueSoonRow(_ item: DueSoonItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if let d = item.dueDate {
                    Text(d, style: .date)
                        .font(.caption)
                        .foregroundStyle(Color.reserveSecondary)
                }
            }
            Spacer()
            Text(currency(item.amount))
                .font(.subheadline)
                .fontWeight(.medium)
            if item.isPastDue {
                Text("Past Due")
                    .font(.caption2)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.reserveRed)
                    .clipShape(Capsule())
            } else if item.isPaid {
                Text("Paid")
                    .font(.caption2)
                    .foregroundStyle(Color.reserveGreen)
            }
        }
        .padding(.vertical, 4)
    }

    private func ensurePeriodSelected() {
        guard selectedPeriodKey.isEmpty, let s = settings else { return }
        selectedPeriodKey = periodService.currentPeriodKey(viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
    }

    @ViewBuilder
    private var settingsSheet: some View {
        if let s = settings {
            SettingsSheet(settings: s, periodKey: $selectedPeriodKey)
        }
    }

    @ViewBuilder
    private var quickAddSpendSheet: some View {
        AddTransactionSheet(periodKey: selectedPeriodKey, planItems: planItems)
    }

    private func currency(_ value: Decimal) -> String {
        let n = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: n) ?? "$0.00"
    }
}
