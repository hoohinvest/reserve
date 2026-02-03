//
//  AddTransactionSheet.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct AddTransactionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    var periodKey: String
    var planItems: [PlanItem]

    @State private var amount: Double = 0
    @State private var selectedPlanItemId: UUID?
    @State private var date = Date()
    @State private var note = ""
    @State private var merchant = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    HStack {
                        Text("$")
                        TextField("0.00", value: $amount, format: .number)
                            .keyboardType(.decimalPad)
                    }
                }
                Section("Category") {
                    Picker("Category", selection: $selectedPlanItemId) {
                        Text("— None —").tag(nil as UUID?)
                        ForEach(planItems, id: \.id) { item in
                            Text(item.name).tag(item.id as UUID?)
                        }
                    }
                }
                Section("Date") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                Section("Details") {
                    TextField("Note", text: $note)
                    TextField("Merchant (optional)", text: $merchant)
                }
            }
            .navigationTitle("Add Spend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(amount <= 0)
                }
            }
        }
    }

    private func save() {
        let tx = Transaction(
            amount: Decimal(amount),
            planItemId: selectedPlanItemId,
            date: date,
            note: note,
            merchant: merchant.isEmpty ? nil : merchant
        )
        modelContext.insert(tx)
        try? modelContext.save()
        dismiss()
    }
}
