//
//  SubscriptionsSheet.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct SubscriptionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    var items: [PlanItem]
    var periodKey: String
    var periodInfo: PeriodInfo?
    var settings: AppSettings?
    var periodPaid: [PeriodPaid]
    var onTogglePaid: (UUID, Bool) -> Void
    var onEdit: (PlanItem) -> Void

    private let budgetService = BudgetService()
    @State private var editingItem: PlanItem?

    private func isPaid(planItemId: UUID) -> Bool {
        periodPaid.first { $0.periodKey == periodKey && $0.planItemId == planItemId }?.isPaid ?? false
    }

    var body: some View {
        NavigationStack {
            List {
                if let s = settings, let info = periodInfo {
                    ForEach(items, id: \.id) { item in
                        let budget = budgetService.budgetForPeriod(monthlyAmount: item.monthlyAmount, payFrequency: s.payFrequency, periodInfo: info)
                        HStack {
                            Button {
                                onTogglePaid(item.id, !isPaid(planItemId: item.id))
                            } label: {
                                Image(systemName: isPaid(planItemId: item.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(isPaid(planItemId: item.id) ? Color.reserveGreen : Color.reserveSecondary)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                if let day = item.dueDayOfMonth {
                                    Text("Due day \(day)")
                                        .font(.caption)
                                        .foregroundStyle(Color.reserveSecondary)
                                }
                            }
                            Spacer()
                            Text(currency(budget))
                                .font(.subheadline)
                                .foregroundStyle(Color.reserveSecondary)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { editingItem = item }
                        .contextMenu {
                            Button { editingItem = item } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Subscriptions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(item: $editingItem) { item in
                EditPlanItemSheet(item: item)
            }
        }
    }

    private func currency(_ value: Decimal) -> String {
        let n = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: n) ?? "$0.00"
    }
}
