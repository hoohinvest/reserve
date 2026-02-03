//
//  SeedData.swift
//  Reserve
//

import Foundation
import SwiftData

enum SeedData {
    static func seed(context: ModelContext) {
        let settings = AppSettings(
            monthlyIncome: 5000,
            payFrequency: .biweekly,
            paydayStartDate: AppSettings.defaultPaydayStart,
            periodViewMode: .paycheck
        )
        context.insert(settings)

        var order = 0
        let solid: [(String, Decimal, Int?)] = [
            ("Rent", 1200, 1),
            ("Internet", 60, 15),
            ("Utilities", 120, 20),
            ("Student Loans", 350, 5),
            ("Medical Debt", 150, 10),
            ("Phone", 80, 1)
        ]
        for (name, amount, day) in solid {
            let item = PlanItem(
                name: name,
                monthlyAmount: amount,
                bucketType: .solid,
                dueDayOfMonth: day,
                sortOrder: order
            )
            order += 1
            context.insert(item)
        }

        let liquid: [(String, Decimal, Int?)] = [
            ("Food/Groceries", 500, nil),
            ("Gas", 200, nil),
            ("Misc", 300, nil)
        ]
        for (name, amount, day) in liquid {
            let item = PlanItem(
                name: name,
                monthlyAmount: amount,
                bucketType: .liquid,
                dueDayOfMonth: day,
                sortOrder: order
            )
            order += 1
            context.insert(item)
        }

        let subscriptions: [(String, Decimal, Int?)] = [
            ("Cursor", 20, 1),
            ("ChatGPT", 20, 15),
            ("Apple Music", 11, 1),
            ("iCloud Storage", 3, 1),
            ("Opus Clips", 10, 10)
        ]
        for (name, amount, day) in subscriptions {
            let item = PlanItem(
                name: name,
                monthlyAmount: amount,
                bucketType: .subscription,
                dueDayOfMonth: day,
                sortOrder: order
            )
            order += 1
            context.insert(item)
        }

        try? context.save()
    }
}
