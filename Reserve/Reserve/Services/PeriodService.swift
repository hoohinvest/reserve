//
//  PeriodService.swift
//  Reserve
//

import Foundation
import SwiftData

struct PeriodInfo: Identifiable, Equatable {
    let id: String
    let key: String
    let start: Date
    let end: Date
    let label: String
}

final class PeriodService {
    private let calendar: Calendar = {
        var cal = Calendar.current
        cal.firstWeekday = 2 // Monday
        cal.timeZone = TimeZone.current
        return cal
    }()

    /// User's pay frequency (from settings).
    func periodKey(
        for date: Date,
        viewMode: PeriodViewMode,
        paydayStart: Date
    ) -> String {
        switch viewMode {
        case .paycheck:
            return paycheckPeriodKey(for: date, paydayStart: paydayStart)
        case .week:
            return weekPeriodKey(for: date)
        case .month:
            return monthPeriodKey(for: date)
        }
    }

    func periodInfo(
        for periodKey: String,
        viewMode: PeriodViewMode,
        paydayStart: Date
    ) -> PeriodInfo? {
        switch viewMode {
        case .paycheck:
            return paycheckPeriodInfo(key: periodKey, paydayStart: paydayStart)
        case .week:
            return weekPeriodInfo(key: periodKey)
        case .month:
            return monthPeriodInfo(key: periodKey)
        }
    }

    /// List of periods for selector: current and a few past/future.
    func periodsForSelector(
        viewMode: PeriodViewMode,
        paydayStart: Date,
        count: Int = 7
    ) -> [PeriodInfo] {
        let center = count / 2
        switch viewMode {
        case .paycheck:
            return paycheckPeriods(paydayStart: paydayStart, centerIndex: center, total: count)
        case .week:
            return weekPeriods(centerIndex: center, total: count)
        case .month:
            return monthPeriods(centerIndex: center, total: count)
        }
    }

    /// Current period key based on today.
    func currentPeriodKey(
        viewMode: PeriodViewMode,
        paydayStart: Date
    ) -> String {
        periodKey(for: Date(), viewMode: viewMode, paydayStart: paydayStart)
    }

    // MARK: - Paycheck (biweekly from payday start)

    private func paycheckPeriodKey(for date: Date, paydayStart: Date) -> String {
        let start = calendar.startOfDay(for: paydayStart)
        let day = calendar.startOfDay(for: date)
        let daysBetween = calendar.dateComponents([.day], from: start, to: day).day ?? 0
        let periodIndex = daysBetween / 14
        let periodStart = calendar.date(byAdding: .day, value: periodIndex * 14, to: start)!
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let startStr = formatter.string(from: periodStart)
        let endDate = calendar.date(byAdding: .day, value: 13, to: periodStart)!
        let endStr = formatter.string(from: endDate)
        return "paycheck_\(startStr)_\(endStr)"
    }

    private func paycheckPeriodInfo(key: String, paydayStart: Date) -> PeriodInfo? {
        guard key.hasPrefix("paycheck_") else { return nil }
        let parts = key.dropFirst(9).split(separator: "_")
        guard parts.count == 2 else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let start = formatter.date(from: String(parts[0])),
              let end = formatter.date(from: String(parts[1])) else { return nil }
        let label = "\(formatter.string(from: start)) – \(formatter.string(from: end))"
        return PeriodInfo(id: key, key: key, start: start, end: end, label: label)
    }

    private func paycheckPeriods(paydayStart: Date, centerIndex: Int, total: Int) -> [PeriodInfo] {
        let today = Date()
        let currentKey = paycheckPeriodKey(for: today, paydayStart: paydayStart)
        guard var info = paycheckPeriodInfo(key: currentKey, paydayStart: paydayStart) else {
            return []
        }
        var list: [PeriodInfo] = []
        let periodDuration = 14
        for i in (-centerIndex)..<(total - centerIndex) {
            let start = calendar.date(byAdding: .day, value: i * periodDuration, to: info.start)!
            let end = calendar.date(byAdding: .day, value: periodDuration - 1, to: start)!
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let key = "paycheck_\(formatter.string(from: start))_\(formatter.string(from: end))"
            let label = "\(formatter.string(from: start)) – \(formatter.string(from: end))"
            list.append(PeriodInfo(id: key, key: key, start: start, end: end, label: label))
        }
        return list
    }

    // MARK: - Week (Monday–Sunday)

    private func weekPeriodKey(for date: Date) -> String {
        let comp = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return "week_\(comp.yearForWeekOfYear!)_\(comp.weekOfYear!)"
    }

    private func weekPeriodInfo(key: String) -> PeriodInfo? {
        guard key.hasPrefix("week_") else { return nil }
        let parts = key.dropFirst(5).split(separator: "_")
        guard parts.count == 2,
              let year = Int(parts[0]),
              let week = Int(parts[1]) else { return nil }
        var comp = DateComponents()
        comp.yearForWeekOfYear = year
        comp.weekOfYear = week
        comp.weekday = 2 // Monday
        guard let start = calendar.date(from: comp) else { return nil }
        let end = calendar.date(byAdding: .day, value: 6, to: start)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let label = "\(formatter.string(from: start)) – \(formatter.string(from: end))"
        return PeriodInfo(id: key, key: key, start: start, end: end, label: label)
    }

    private func weekPeriods(centerIndex: Int, total: Int) -> [PeriodInfo] {
        let today = Date()
        let currentKey = weekPeriodKey(for: today)
        guard let info = weekPeriodInfo(key: currentKey) else { return [] }
        var list: [PeriodInfo] = []
        for i in (-centerIndex)..<(total - centerIndex) {
            let start = calendar.date(byAdding: .weekOfYear, value: i, to: info.start)!
            let end = calendar.date(byAdding: .day, value: 6, to: start)!
            let comp = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: start)
            let key = "week_\(comp.yearForWeekOfYear!)_\(comp.weekOfYear!)"
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            let label = "\(formatter.string(from: start)) – \(formatter.string(from: end))"
            list.append(PeriodInfo(id: key, key: key, start: start, end: end, label: label))
        }
        return list
    }

    // MARK: - Month

    private func monthPeriodKey(for date: Date) -> String {
        let comp = calendar.dateComponents([.year, .month], from: date)
        return "month_\(comp.year!)_\(comp.month!)"
    }

    private func monthPeriodInfo(key: String) -> PeriodInfo? {
        guard key.hasPrefix("month_") else { return nil }
        let parts = key.dropFirst(6).split(separator: "_")
        guard parts.count == 2,
              let year = Int(parts[0]),
              let month = Int(parts[1]) else { return nil }
        var comp = DateComponents()
        comp.year = year
        comp.month = month
        comp.day = 1
        guard let start = calendar.date(from: comp) else { return nil }
        guard let end = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: start) else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        let label = formatter.string(from: start)
        return PeriodInfo(id: key, key: key, start: start, end: end, label: label)
    }

    private func monthPeriods(centerIndex: Int, total: Int) -> [PeriodInfo] {
        let today = Date()
        let currentKey = monthPeriodKey(for: today)
        guard let info = monthPeriodInfo(key: currentKey) else { return [] }
        var list: [PeriodInfo] = []
        for i in (-centerIndex)..<(total - centerIndex) {
            guard let start = calendar.date(byAdding: .month, value: i, to: info.start) else { continue }
            let comp = calendar.dateComponents([.year, .month], from: start)
            let key = "month_\(comp.year!)_\(comp.month!)"
            guard let end = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: start) else { continue }
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM yyyy"
            let label = formatter.string(from: start)
            list.append(PeriodInfo(id: key, key: key, start: start, end: end, label: label))
        }
        return list
    }

    /// Whether a due day falls within period [start, end].
    func isDueInPeriod(dueDay: Int, periodStart: Date, periodEnd: Date) -> Bool {
        let yearStart = calendar.component(.year, from: periodStart)
        let yearEnd = calendar.component(.year, from: periodEnd)
        let monthStart = calendar.component(.month, from: periodStart)
        let monthEnd = calendar.component(.month, from: periodEnd)
        for year in yearStart...yearEnd {
            let monthRange = (year == yearStart ? monthStart : 1)...(year == yearEnd ? monthEnd : 12)
            for month in monthRange {
                var comp = DateComponents()
                comp.year = year
                comp.month = month
                comp.day = min(dueDay, daysInMonth(year: year, month: month))
                if let dueDate = calendar.date(from: comp),
                   dueDate >= periodStart,
                   dueDate <= periodEnd {
                    return true
                }
            }
        }
        return false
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

    /// Past due: due day in current month has passed and not paid.
    func isPastDue(dueDay: Int, periodEnd: Date, isPaid: Bool) -> Bool {
        if isPaid { return false }
        let now = Date()
        let endOfPeriodMonth = calendar.date(bySetting: .day, value: 1, of: periodEnd).flatMap {
            calendar.date(byAdding: .month, value: 1, to: $0)
        } ?? now
        var comp = calendar.dateComponents([.year, .month], from: periodEnd)
        comp.day = min(dueDay, daysInMonth(year: comp.year!, month: comp.month!))
        guard let dueDate = calendar.date(from: comp) else { return false }
        return now > dueDate && periodEnd >= dueDate
    }
}
