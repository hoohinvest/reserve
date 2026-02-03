//
//  BudgetAdjustment.swift
//  Reserve
//

import Foundation
import SwiftData

@Model
final class BudgetAdjustment {
    var id: UUID
    var periodKey: String
    var planItemId: UUID
    /// Amount to add to the computed budget for this period (can be negative).
    var amount: Decimal
    var createdAt: Date

    init(
        id: UUID = UUID(),
        periodKey: String,
        planItemId: UUID,
        amount: Decimal,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.periodKey = periodKey
        self.planItemId = planItemId
        self.amount = amount
        self.createdAt = createdAt
    }
}
