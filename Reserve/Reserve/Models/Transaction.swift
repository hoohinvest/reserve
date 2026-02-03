//
//  Transaction.swift
//  Reserve
//

import Foundation
import SwiftData

@Model
final class Transaction {
    var id: UUID
    var amount: Decimal
    var planItemId: UUID?
    var date: Date
    var note: String
    var merchant: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        amount: Decimal,
        planItemId: UUID?,
        date: Date = Date(),
        note: String = "",
        merchant: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.amount = amount
        self.planItemId = planItemId
        self.date = date
        self.note = note
        self.merchant = merchant
        self.createdAt = createdAt
    }
}
