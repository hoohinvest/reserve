//
//  SpendTab.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct SpendTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @Query(sort: \PlanItem.sortOrder) private var planItems: [PlanItem]
    @Query private var settingsList: [AppSettings]

    @AppStorage("selectedPeriodKey") private var selectedPeriodKey: String = ""
    @State private var showAddTransaction = false

    private var settings: AppSettings? { settingsList.first }
    private let periodService = PeriodService()

    private func ensurePeriodSelected() {
        guard selectedPeriodKey.isEmpty, let s = settings else { return }
        selectedPeriodKey = periodService.currentPeriodKey(viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
    }

    private var periodInfo: PeriodInfo? {
        guard let s = settings else { return nil }
        return periodService.periodInfo(for: selectedPeriodKey, viewMode: s.periodViewMode, paydayStart: s.paydayStartDate)
    }

    private var filteredTransactions: [Transaction] {
        guard let info = periodInfo else { return [] }
        let cal = Calendar.current
        let start = cal.startOfDay(for: info.start)
        let end = cal.startOfDay(for: info.end)
        return transactions.filter { tx in
            let d = cal.startOfDay(for: tx.date)
            return d >= start && d <= end
        }
    }

    var body: some View {
        NavigationStack {
            List {
                periodSelector
                ForEach(filteredTransactions, id: \.id) { tx in
                    transactionRow(tx)
                }
            }
            .listStyle(.insetGrouped)
            .background(Color.reserveBackground)
            .navigationTitle("Spend")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAddTransaction = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionSheet(periodKey: selectedPeriodKey, planItems: planItems)
            }
            .onAppear { ensurePeriodSelected() }
        }
    }

    private var periodSelector: some View {
        Section {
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
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private func transactionRow(_ tx: Transaction) -> some View {
        let categoryName = tx.planItemId.flatMap { id in planItems.first(where: { $0.id == id })?.name } ?? "Uncategorized"
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(categoryName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if !tx.note.isEmpty {
                    Text(tx.note)
                        .font(.caption)
                        .foregroundStyle(Color.reserveSecondary)
                }
                if let m = tx.merchant, !m.isEmpty {
                    Text(m)
                        .font(.caption2)
                        .foregroundStyle(Color.reserveSecondary)
                }
                Text(tx.date, style: .date)
                    .font(.caption2)
                    .foregroundStyle(Color.reserveSecondary)
            }
            Spacer()
            Text(currency(tx.amount))
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }

    private func currency(_ value: Decimal) -> String {
        let n = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: n) ?? "$0.00"
    }
}
