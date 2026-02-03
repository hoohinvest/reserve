//
//  BudgetAdjustmentSheet.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct BudgetAdjustmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    var item: PlanItem
    var periodKey: String

    @Query private var adjustments: [BudgetAdjustment]
    @State private var adjustmentAmount: Double = 0

    private var existingAdjustment: BudgetAdjustment? {
        adjustments.first { $0.periodKey == periodKey && $0.planItemId == item.id }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Adjust budget for \(item.name) this period.")
                        .font(.subheadline)
                        .foregroundStyle(Color.reserveSecondary)
                }
                Section("Adjustment amount") {
                    HStack {
                        Text("$")
                        TextField("0", value: $adjustmentAmount, format: .number)
                            .keyboardType(.decimalPad)
                    }
                    Text("Positive = add to budget, negative = reduce.")
                        .font(.caption)
                        .foregroundStyle(Color.reserveSecondary)
                }
            }
            .navigationTitle("Adjust budget")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let existing = existingAdjustment {
                    adjustmentAmount = NSDecimalNumber(decimal: existing.amount).doubleValue
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
    }

    private func save() {
        let amount = Decimal(adjustmentAmount)
        if let existing = existingAdjustment {
            existing.amount = amount
        } else {
            let adj = BudgetAdjustment(periodKey: periodKey, planItemId: item.id, amount: amount)
            modelContext.insert(adj)
        }
        try? modelContext.save()
        dismiss()
    }
}
