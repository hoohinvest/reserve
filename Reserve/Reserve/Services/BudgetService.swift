//
//  BudgetService.swift
//  Reserve
//

import Foundation
import SwiftData

struct CategoryBudgetRow: Identifiable {
    let id: UUID
    let name: String
    let bucketType: BucketType
    let computedBudget: Decimal
    let adjustment: Decimal
    let transferIn: Decimal
    let transferOut: Decimal
    var effectiveBudget: Decimal {
        computedBudget + adjustment + transferIn - transferOut
    }
    let spent: Decimal
    var remaining: Decimal { effectiveBudget - spent }
    var isOverSpent: Bool { spent > effectiveBudget }
}

struct DueSoonItem: Identifiable {
    let id: UUID
    let name: String
    let amount: Decimal
    let dueDate: Date?
    let isPastDue: Bool
    let isPaid: Bool
}

final class BudgetService {
    private let periodService = PeriodService()

    /// Per-period budget from monthly amount.
    /// Biweekly: monthlyAmount * 12 / 26; Weekly: monthlyAmount * 12 / 52; Monthly: monthlyAmount.
    func budgetForPeriod(monthlyAmount: Decimal, payFrequency: PayFrequency, periodInfo: PeriodInfo) -> Decimal {
        switch payFrequency {
        case .biweekly:
            return monthlyAmount * 12 / 26
        case .weekly:
            if periodInfo.key.hasPrefix("week_") {
                return monthlyAmount * 12 / 52
            }
            if periodInfo.key.hasPrefix("paycheck_") {
                return monthlyAmount * 12 / 26
            }
            if periodInfo.key.hasPrefix("month_") {
                return monthlyAmount
            }
            return monthlyAmount * 12 / 26
        case .monthly:
            if periodInfo.key.hasPrefix("month_") {
                return monthlyAmount
            }
            if periodInfo.key.hasPrefix("week_") {
                let daysInPeriod = 7
                let daysInMonth = 30
                return monthlyAmount * Decimal(daysInPeriod) / Decimal(daysInMonth)
            }
            if periodInfo.key.hasPrefix("paycheck_") {
                return monthlyAmount * 12 / 26
            }
            return monthlyAmount
        }
    }

    func periodIncome(monthlyIncome: Decimal, payFrequency: PayFrequency, periodInfo: PeriodInfo) -> Decimal {
        if periodInfo.key.hasPrefix("month_") {
            return monthlyIncome
        }
        if periodInfo.key.hasPrefix("week_") {
            return monthlyIncome * 12 / 52
        }
        if periodInfo.key.hasPrefix("paycheck_") {
            return monthlyIncome * 12 / 26
        }
        return monthlyIncome * 12 / 26
    }

    func categoryBudgets(
        periodKey: String,
        periodInfo: PeriodInfo,
        payFrequency: PayFrequency,
        planItems: [PlanItem],
        adjustments: [BudgetAdjustment],
        transfers: [Transfer],
        transactions: [Transaction]
    ) -> [CategoryBudgetRow] {
        let planItemIds = Set(planItems.map(\.id))
        var adjustmentByItem: [UUID: Decimal] = [:]
        for adj in adjustments where adj.periodKey == periodKey && planItemIds.contains(adj.planItemId) {
            adjustmentByItem[adj.planItemId, default: 0] += adj.amount
        }
        var transferIn: [UUID: Decimal] = [:]
        var transferOut: [UUID: Decimal] = [:]
        for t in transfers where t.periodKey == periodKey {
            transferOut[t.fromPlanItemId, default: 0] += t.amount
            transferIn[t.toPlanItemId, default: 0] += t.amount
        }
        var spentByItem: [UUID: Decimal] = [:]
        for tx in transactions where tx.planItemId != nil && periodContains(periodInfo, date: tx.date) {
            spentByItem[tx.planItemId!, default: 0] += tx.amount
        }
        return planItems.map { item in
            let computed = budgetForPeriod(monthlyAmount: item.monthlyAmount, payFrequency: payFrequency, periodInfo: periodInfo)
            let adj = adjustmentByItem[item.id] ?? 0
            let inVal = transferIn[item.id] ?? 0
            let outVal = transferOut[item.id] ?? 0
            let spent = spentByItem[item.id] ?? 0
            return CategoryBudgetRow(
                id: item.id,
                name: item.name,
                bucketType: item.bucketType,
                computedBudget: computed,
                adjustment: adj,
                transferIn: inVal,
                transferOut: outVal,
                spent: spent
            )
        }
    }

    func totalPlanned(rows: [CategoryBudgetRow]) -> Decimal {
        rows.map(\.effectiveBudget).reduce(0, +)
    }

    func reserve(
        periodIncome: Decimal,
        totalPlanned: Decimal
    ) -> Decimal {
        periodIncome - totalPlanned
    }

    func hasLiquidOverspend(rows: [CategoryBudgetRow]) -> Bool {
        rows.contains { $0.bucketType == .liquid && $0.isOverSpent }
    }

    func dueSoonItems(
        periodInfo: PeriodInfo,
        planItems: [PlanItem],
        periodPaid: [PeriodPaid],
        payFrequency: PayFrequency
    ) -> [DueSoonItem] {
        var result: [DueSoonItem] = []
        for item in planItems where item.dueDayOfMonth != nil {
            let dueDay = item.dueDayOfMonth!
            let isInPeriod = periodService.isDueInPeriod(dueDay: dueDay, periodStart: periodInfo.start, periodEnd: periodInfo.end)
            if !isInPeriod { continue }
            let paid = periodPaid.first { $0.periodKey == periodInfo.key && $0.planItemId == item.id }?.isPaid ?? false
            var dueDate: Date?
            let comp = calendar.dateComponents([.year, .month], from: periodInfo.start)
            if let y = comp.year, let m = comp.month {
                var dc = DateComponents()
                dc.year = y
                dc.month = m
                dc.day = min(dueDay, daysInMonth(year: y, month: m))
                dueDate = calendar.date(from: dc)
            }
            let pastDue = periodService.isPastDue(dueDay: dueDay, periodEnd: periodInfo.end, isPaid: paid)
            let amount = budgetForPeriod(monthlyAmount: item.monthlyAmount, payFrequency: payFrequency, periodInfo: periodInfo)
            result.append(DueSoonItem(
                id: item.id,
                name: item.name,
                amount: amount,
                dueDate: dueDate,
                isPastDue: pastDue,
                isPaid: paid
            ))
        }
        return result.sorted { ($0.dueDate ?? .distantPast) < ($1.dueDate ?? .distantPast) }
    }

    private var calendar: Calendar {
        var cal = Calendar.current
        cal.firstWeekday = 2
        return cal
    }

    private func periodContains(_ period: PeriodInfo, date: Date) -> Bool {
        let d = calendar.startOfDay(for: date)
        let start = calendar.startOfDay(for: period.start)
        let end = calendar.startOfDay(for: period.end)
        return d >= start && d <= end
    }

    private func daysInMonth(year: Int, month: Int) -> Int {
        var comp = DateComponents()
        comp.year = year
        comp.month = month
        comp.day = 1
        guard let date = calendar.date(from: comp),
              let range = calendar.range(of: .day, in: .month, for: date) else { return 31 }
        return range.count
    }
}
