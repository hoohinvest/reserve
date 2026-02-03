//
//  AppSettings.swift
//  Reserve
//

import Foundation
import SwiftData

enum PayFrequency: String, Codable, CaseIterable {
    case weekly = "Weekly"
    case biweekly = "Biweekly"
    case monthly = "Monthly"
}

enum PeriodViewMode: String, Codable, CaseIterable {
    case paycheck = "Paycheck"
    case week = "Week"
    case month = "Month"
}

@Model
final class AppSettings {
    var id: UUID
    var monthlyIncome: Decimal
    var payFrequencyRaw: String
    var paydayStartDate: Date
    var periodViewModeRaw: String
    var createdAt: Date
    var updatedAt: Date

    var payFrequency: PayFrequency {
        get { PayFrequency(rawValue: payFrequencyRaw) ?? .biweekly }
        set { payFrequencyRaw = newValue.rawValue; updatedAt = Date() }
    }

    var periodViewMode: PeriodViewMode {
        get { PeriodViewMode(rawValue: periodViewModeRaw) ?? .paycheck }
        set { periodViewModeRaw = newValue.rawValue; updatedAt = Date() }
    }

    init(
        id: UUID = UUID(),
        monthlyIncome: Decimal = 5000,
        payFrequency: PayFrequency = .biweekly,
        paydayStartDate: Date = Self.defaultPaydayStart,
        periodViewMode: PeriodViewMode = .paycheck,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.monthlyIncome = monthlyIncome
        self.payFrequencyRaw = payFrequency.rawValue
        self.paydayStartDate = paydayStartDate
        self.periodViewModeRaw = periodViewMode.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    static var defaultPaydayStart: Date {
        var cal = Calendar.current
        cal.firstWeekday = 2 // Monday
        var comp = cal.dateComponents([.year, .month], from: Date())
        comp.day = 15
        return cal.date(from: comp) ?? Date()
    }
}
