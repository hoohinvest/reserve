//
//  PlanTab.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct PlanTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PlanItem.sortOrder) private var planItems: [PlanItem]
    @Query private var settingsList: [AppSettings]
    @Query private var adjustments: [BudgetAdjustment]
    @Query private var transfers: [Transfer]
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @Query private var periodPaidList: [PeriodPaid]

    @AppStorage("selectedPeriodKey") private var selectedPeriodKey: String = ""
    @State private var showSubscriptionsSheet = false
    @State private var editingItem: PlanItem?
    @State private var showAdjustment = false
    @State private var adjustmentItem: PlanItem?
    @State private var showTransferSheet = false

    private var settings: AppSettings? { settingsList.first }
    private let periodService = PeriodService()
    private let budgetService = BudgetService()

    private var periodInfo: PeriodInfo? {
        guard let s = settings else { return nil }
        return periodService.periodInfo(for: selectedPeriodKey, viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
    }

    private var solidItems: [PlanItem] {
        planItems.filter { $0.bucketType == .solid }
    }

    private var liquidItems: [PlanItem] {
        planItems.filter { $0.bucketType == .liquid }
    }

    private var subscriptionItems: [PlanItem] {
        planItems.filter { $0.bucketType == .subscription }
    }

    private func rows(for items: [PlanItem]) -> [CategoryBudgetRow] {
        guard let s = settings, let info = periodInfo else { return [] }
        return budgetService.categoryBudgets(
            periodKey: selectedPeriodKey,
            periodInfo: info,
            payFrequency: s.payFrequency,
            planItems: items,
            adjustments: adjustments,
            transfers: transfers,
            transactions: transactions
        )
    }

    private func isPaid(planItemId: UUID) -> Bool {
        periodPaidList.first { $0.periodKey == selectedPeriodKey && $0.planItemId == planItemId }?.isPaid ?? false
    }

    private func setPaid(planItemId: UUID, paid: Bool) {
        if let existing = periodPaidList.first(where: { $0.periodKey == selectedPeriodKey && $0.planItemId == planItemId }) {
            existing.isPaid = paid
            existing.updatedAt = Date()
        } else {
            let p = PeriodPaid(periodKey: selectedPeriodKey, planItemId: planItemId, isPaid: paid)
            modelContext.insert(p)
        }
        try? modelContext.save()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    periodSelector
                    solidSection
                    liquidSection
                }
                .padding()
            }
            .background(Color.reserveBackground)
            .navigationTitle("Plan")
            .sheet(isPresented: $showSubscriptionsSheet) { subscriptionsSheet }
            .sheet(item: $editingItem) { item in
                EditPlanItemSheet(item: item)
            }
            .sheet(item: $adjustmentItem) { item in
                BudgetAdjustmentSheet(item: item, periodKey: selectedPeriodKey)
            }
            .sheet(isPresented: $showTransferSheet) {
                TransferSheet(liquidItems: liquidItems, periodKey: selectedPeriodKey)
            }
            .onAppear { ensurePeriodSelected() }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Transfer") { showTransferSheet = true }
                        .disabled(liquidItems.count < 2)
                }
            }
        }
    }

    private func ensurePeriodSelected() {
        guard selectedPeriodKey.isEmpty, let s = settings else { return }
        selectedPeriodKey = periodService.currentPeriodKey(viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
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

    private var solidSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Solid Costs")
                .font(.headline)
            ForEach(rows(for: solidItems)) { row in
                planRow(row, canTogglePaid: true)
            }
        }
    }

    private var liquidSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Liquid Costs")
                .font(.headline)
            ForEach(rows(for: liquidItems)) { row in
                planRow(row, canTogglePaid: false)
            }
            subscriptionsRow
        }
    }

    private var subscriptionsRow: some View {
        Button {
            showSubscriptionsSheet = true
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Subscriptions")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(Color.reserveSecondary)
                    }
                    Text("\(subscriptionItems.count) items")
                        .font(.caption)
                        .foregroundStyle(Color.reserveSecondary)
                }
                Spacer()
                if let s = settings, let info = periodInfo {
                    let total = subscriptionItems.reduce(Decimal(0)) { sum, item in
                        sum + budgetService.budgetForPeriod(monthlyAmount: item.monthlyAmount, payFrequency: s.payFrequency, periodInfo: info)
                    }
                    Text(currency(total))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                }
            }
            .padding()
            .background(Color.reserveCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.reserveBorder, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func planRow(_ row: CategoryBudgetRow, canTogglePaid: Bool) -> some View {
        let paid = isPaid(planItemId: row.id)
        return HStack {
            if canTogglePaid || row.bucketType == .subscription {
                Button {
                    setPaid(planItemId: row.id, paid: !paid)
                } label: {
                    Image(systemName: paid ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(paid ? Color.reserveGreen : Color.reserveSecondary)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(row.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    if let item = planItems.first(where: { $0.id == row.id }), let day = item.dueDayOfMonth {
                        Text("Due \(day)")
                            .font(.caption2)
                            .foregroundStyle(Color.reserveSecondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.reserveBackground)
                            .clipShape(Capsule())
                    }
                }
                Text(currency(row.effectiveBudget))
                    .font(.caption)
                    .foregroundStyle(Color.reserveSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(currency(row.spent))
                    .font(.subheadline)
                if row.isOverSpent {
                    Text("Over")
                        .font(.caption2)
                        .foregroundStyle(Color.reserveRed)
                }
            }
        }
        .padding()
        .background(Color.reserveCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.reserveBorder, lineWidth: 1))
        .contentShape(Rectangle())
        .onTapGesture {
            if let item = planItems.first(where: { $0.id == row.id }) {
                editingItem = item
            }
        }
        .contextMenu {
            Button { adjustmentItem = planItems.first(where: { $0.id == row.id }) } label: {
                Label("Adjust budget", systemImage: "slider.horizontal.3")
            }
        }
    }

    @ViewBuilder
    private var subscriptionsSheet: some View {
        SubscriptionsSheet(
            items: subscriptionItems,
            periodKey: selectedPeriodKey,
            periodInfo: periodInfo,
            settings: settings,
            periodPaid: periodPaidList,
            onTogglePaid: setPaid,
            onEdit: { _ in }
        )
    }

    private func currency(_ value: Decimal) -> String {
        let n = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: n) ?? "$0.00"
    }
}
