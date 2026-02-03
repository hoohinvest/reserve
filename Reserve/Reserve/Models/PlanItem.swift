//
//  PlanItem.swift
//  Reserve
//

import Foundation
import SwiftData

enum BucketType: String, Codable, CaseIterable {
    case solid
    case liquid
    case subscription
}

@Model
final class PlanItem: Identifiable {
    var id: UUID
    var name: String
    var monthlyAmount: Decimal
    var bucketTypeRaw: String
    /// Day of month (1–31) when this item is due; nil if not applicable.
    var dueDayOfMonth: Int?
    var sortOrder: Int
    var createdAt: Date

    var bucketType: BucketType {
        get { BucketType(rawValue: bucketTypeRaw) ?? .liquid }
        set { bucketTypeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        name: String,
        monthlyAmount: Decimal,
        bucketType: BucketType,
        dueDayOfMonth: Int? = nil,
        sortOrder: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.monthlyAmount = monthlyAmount
        self.bucketTypeRaw = bucketType.rawValue
        self.dueDayOfMonth = dueDayOfMonth
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}
