//
//  RelativeTimeFormatter.swift
//  MossKitExtension
//

import Foundation

/// Formats relative time using elapsed time within a day and calendar boundaries across days.
///
/// Output uses full unit names. The preceding calendar day uses the system's named
/// relative formatter; other calendar days use a numeric day count.
public struct RelativeTimeFormatter {
    private let namedFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .full
        f.dateTimeStyle = .named
        return f
    }()

    private let numericFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .full
        f.dateTimeStyle = .numeric
        return f
    }()

    private let calendar = Calendar.current

    /// Creates the formatters with their default locale and captures the current calendar.
    public init() {}

    /// The locale used by both named and numeric output; changing it leaves the calendar unchanged.
    public var locale: Locale {
        get { namedFormatter.locale }
        set {
            namedFormatter.locale = newValue
            numericFormatter.locale = newValue
        }
    }

    /// Returns text relative to the current time, read on each call.
    ///
    /// Same-day intervals below 60 seconds use a fixed negative one-minute component.
    /// This existing rule also applies to future dates within the same calendar day.
    /// Across days, the day count uses calendar boundaries rather than elapsed 24-hour periods.
    public func string(from date: Date) -> String {
        let now = Date()

        // Within the same day, describe elapsed minutes or hours.
        if calendar.isDate(date, inSameDayAs: now) {
            let interval = now.timeIntervalSince(date)
            if interval < 60 {
                return namedFormatter.localizedString(from: DateComponents(minute: -1))
            } else {
                return namedFormatter.localizedString(fromTimeInterval: -interval)
            }
        }

        // Across days, compare calendar day boundaries.
        let startOfDate = calendar.startOfDay(for: date)
        let startOfNow  = calendar.startOfDay(for: now)
        let dayDiff = calendar.dateComponents([.day], from: startOfDate, to: startOfNow).day ?? 0

        if dayDiff == 1 {
            // Use the named form for yesterday.
            return namedFormatter.localizedString(for: date, relativeTo: now)
        }

        // Use a numeric day count for other dates.
        return numericFormatter.localizedString(from: DateComponents(day: -dayDiff))
    }
}
