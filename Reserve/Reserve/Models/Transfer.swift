//
//  Transfer.swift
//  Reserve
//

import Foundation
import SwiftData

@Model
final class Transfer {
    var id: UUID
    var fromPlanItemId: UUID
    var toPlanItemId: UUID
    var amount: Decimal
    var periodKey: String
    var date: Date
    var createdAt: Date

    init(
        id: UUID = UUID(),
        fromPlanItemId: UUID,
        toPlanItemId: UUID,
        amount: Decimal,
        periodKey: String,
        date: Date = Date(),
        createdAt: Date = Date()
    ) {
        self.id = id
        self.fromPlanItemId = fromPlanItemId
        self.toPlanItemId = toPlanItemId
        self.amount = amount
        self.periodKey = periodKey
        self.date = date
        self.createdAt = createdAt
    }
}
