//
//  EditPlanItemSheet.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct EditPlanItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var item: PlanItem

    @State private var name: String = ""
    @State private var monthlyAmount: Double = 0
    @State private var bucketType: BucketType = .liquid
    @State private var dueDayOfMonth: Int? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Name", text: $name)
                }
                Section("Monthly amount") {
                    HStack {
                        Text("$")
                        TextField("0", value: $monthlyAmount, format: .number)
                            .keyboardType(.decimalPad)
                    }
                }
                Section("Bucket type") {
                    Picker("Type", selection: $bucketType) {
                        Text("Solid").tag(BucketType.solid)
                        Text("Liquid").tag(BucketType.liquid)
                        Text("Subscription").tag(BucketType.subscription)
                    }
                    .pickerStyle(.segmented)
                }
                Section("Due date") {
                    Picker("Due day of month", selection: Binding(
                        get: { dueDayOfMonth.map { String($0) } ?? "None" },
                        set: { dueDayOfMonth = $0 == "None" ? nil : Int($0) }
                    )) {
                        Text("None").tag("None")
                        ForEach(1...31, id: \.self) { d in
                            Text("\(d)").tag("\(d)")
                        }
                    }
                }
            }
            .navigationTitle("Edit item")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                name = item.name
                monthlyAmount = NSDecimalNumber(decimal: item.monthlyAmount).doubleValue
                bucketType = item.bucketType
                dueDayOfMonth = item.dueDayOfMonth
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
        item.name = name
        item.monthlyAmount = Decimal(monthlyAmount)
        item.bucketType = bucketType
        item.dueDayOfMonth = dueDayOfMonth
        try? item.modelContext?.save()
        dismiss()
    }
}
