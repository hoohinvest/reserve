//
//  TransferSheet.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct TransferSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    var liquidItems: [PlanItem]
    var periodKey: String

    @State private var fromItemId: UUID?
    @State private var toItemId: UUID?
    @State private var amount: Double = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("From category") {
                    Picker("From", selection: $fromItemId) {
                        Text("— Select —").tag(nil as UUID?)
                        ForEach(liquidItems, id: \.id) { item in
                            Text(item.name).tag(item.id as UUID?)
                        }
                    }
                }
                Section("To category") {
                    Picker("To", selection: $toItemId) {
                        Text("— Select —").tag(nil as UUID?)
                        ForEach(liquidItems, id: \.id) { item in
                            Text(item.name).tag(item.id as UUID?)
                        }
                    }
                }
                Section("Amount") {
                    HStack {
                        Text("$")
                        TextField("0", value: $amount, format: .number)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Transfer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(amount <= 0 || fromItemId == nil || toItemId == nil || fromItemId == toItemId)
                }
            }
        }
    }

    private func save() {
        guard let from = fromItemId, let to = toItemId, from != to, amount > 0 else { return }
        let transfer = Transfer(
            fromPlanItemId: from,
            toPlanItemId: to,
            amount: Decimal(amount),
            periodKey: periodKey
        )
        modelContext.insert(transfer)
        try? modelContext.save()
        dismiss()
    }
}
