//
//  TimeZone+Additions.swift
//  MossKit
//

import Foundation

public extension TimeZone {
    /// Returns the current UTC offset, such as `UTC+08:00`.
    var utcOffsetString: String {
        let seconds = self.secondsFromGMT()
        let hours = seconds / 3600
        let minutes = abs((seconds % 3600) / 60)
        return String(format: "UTC%+.2d:%.2d", hours, minutes)
    }
}
