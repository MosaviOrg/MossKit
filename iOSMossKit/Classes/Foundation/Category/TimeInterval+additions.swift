//
//  TimeInterval+additions.swift
//  Pods
//

import Foundation

public extension TimeInterval {

    /// Converts a time interval into a formatted time string (e.g., "01:05:09" or "05:09").
    var formattedDurationString: String {
        let totalSeconds = Int(self)
        let seconds = totalSeconds % 60
        let minutes = (totalSeconds / 60) % 60
        let hours = totalSeconds / 3600

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}
