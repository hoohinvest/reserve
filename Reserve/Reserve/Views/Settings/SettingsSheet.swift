//
//  SettingsSheet.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var settings: AppSettings
    @Binding var periodKey: String
    @State private var monthlyIncomeText: String = ""
    private let periodService = PeriodService()

    var body: some View {
        NavigationStack {
            Form {
                Section("Income") {
                    HStack {
                        Text("Monthly income")
                        TextField("0", text: $monthlyIncomeText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                Section("Pay frequency") {
                    Picker("Frequency", selection: $settings.payFrequency) {
                        ForEach(PayFrequency.allCases, id: \.self) { f in
                            Text(f.rawValue).tag(f)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Payday (for Paycheck view)") {
                    DatePicker("Payday start", selection: $settings.paydayStartDate, displayedComponents: .date)
                }
                Section("Period view") {
                    Picker("Show periods as", selection: $settings.periodViewMode) {
                        ForEach(PeriodViewMode.allCases, id: \.self) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                monthlyIncomeText = "\(NSDecimalNumber(decimal: settings.monthlyIncome).doubleValue)"
            }
            .onChange(of: monthlyIncomeText) { _, newValue in
                if let d = Double(newValue), d >= 0 {
                    settings.monthlyIncome = Decimal(d)
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if let d = Double(monthlyIncomeText), d >= 0 {
                            settings.monthlyIncome = Decimal(d)
                        }
                        periodKey = periodService.currentPeriodKey(viewMode: settings.periodViewMode, paydayStart: settings.paydayStartDate)
                        dismiss()
                    }
                }
            }
        }
    }
}
