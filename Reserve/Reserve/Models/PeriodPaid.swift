//
//  PeriodPaid.swift
//  Reserve
//

import Foundation
import SwiftData

@Model
final class PeriodPaid {
    var id: UUID
    var periodKey: String
    var planItemId: UUID
    var isPaid: Bool
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        periodKey: String,
        planItemId: UUID,
        isPaid: Bool,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.periodKey = periodKey
        self.planItemId = planItemId
        self.isPaid = isPaid
        self.updatedAt = updatedAt
    }
}
