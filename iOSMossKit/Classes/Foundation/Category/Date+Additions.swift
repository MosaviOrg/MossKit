//
//  Date+Additions.swift
//  MOSS
//

import Foundation

public extension Date {

    // MARK: Function

    /// Current date is within xx minutes
    func isWithinXXMinutes(xx: Int) -> Bool {
        let currentDate = Date()
        let xxMinutes = TimeInterval(xx * 60)
        let timeDifference = currentDate.timeIntervalSince(self)
        return abs(timeDifference) <= xxMinutes
    }

    /// Current date is within xx days
    func isWithinXXDays(xx: Int) -> Bool {
        let currentDate = Date()
        let calendar = Calendar.current

        if let daysDifference = calendar.dateComponents([.day], from: self, to: currentDate).day {
            return abs(daysDifference) <= xx
        }

        return false
    }

    // MARK: Property

    // 10 digits timestamp
    var currentTimestamp: Int {
        return Int(self.timeIntervalSince1970)
    }

    /// 13 digits timestamp
    var currentTimeMillis: Int {
        return Int(self.timeIntervalSince1970 * 1000)
    }

    var startOfDay: Date {
        let calendar = Calendar.current
        return calendar.startOfDay(for: self)
    }

    /// The last second of the month containing this date, or this date if calculation fails.
    var endOfMonth: Date {
        let calendar = Self.endOfMonthCalendar
        let year = calendar.component(.year, from: self)
        let month = calendar.component(.month, from: self)
        var component = DateComponents(year: year, month: month + 1, day: 1)
        component.second = -1
        let endOfMonth = calendar.date(from: component)
        return endOfMonth ?? self
    }

    // MARK: Format
    var formatHM: String {
        return String(format: "%02d:%02d", hour, minite)
    }

    // MARK: Base
    var year: Int {
        let calendar = Calendar.current
        let dayComponents = calendar.component(.year, from: self)
        return dayComponents
    }

    var month: Int {
        let calendar = Calendar.current
        let dayComponents = calendar.component(.month, from: self)
        return dayComponents
    }

    var day: Int {
        let calendar = Calendar.current
        let dayComponents = calendar.component(.day, from: self)
        return dayComponents
    }

    var hour: Int {
        let calendar = Calendar.current
        let dayComponents = calendar.component(.hour, from: self)
        return dayComponents
    }

    var minite: Int {
        let calendar = Calendar.current
        let dayComponents = calendar.component(.minute, from: self)
        return dayComponents
    }

    var second: Int {
        let calendar = Calendar.current
        let dayComponents = calendar.component(.second, from: self)
        return dayComponents
    }
}

private extension Date {
    static let endOfMonthCalendar = Calendar.current
}
