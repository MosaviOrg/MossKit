//
//  Throttle.swift
//  MOSS
//

import Foundation

/** Example

let throttler = Throttler(interval: 1.0)

func printMessage() {
    print("Message printed at \(Date())")
}

// Simulate rapid consecutive calls.
for _ in 1...10 {
    throttler.throttle {
        printMessage()
    }
}

*/

/// Execution options matching the leading and trailing semantics of lodash throttle.
public struct ThrottleOptions {
    /// Whether to execute immediately at the start of a time window.
    public let leading: Bool
    /// Whether to execute the last invocation at the end of a time window.
    public let trailing: Bool

    public init(leading: Bool = false, trailing: Bool = true) {
        self.leading = leading
        self.trailing = trailing
    }
}

/// Ensures that a function executes at most once during the configured interval.
open class Throttler {
    private var workItem: DispatchWorkItem?
    private var lastRun: Date?
    private let queue: DispatchQueue
    private let interval: TimeInterval
    private let options: ThrottleOptions

    public init(
        interval: TimeInterval,
        options: ThrottleOptions = ThrottleOptions(),
        queue: DispatchQueue = DispatchQueue.main
    ) {
        self.interval = interval
        self.options = options
        self.queue = queue
    }

    public func cancel() {
        self.workItem?.cancel()
        self.workItem = nil
        self.lastRun = nil
    }

    public func throttle(_ block: @escaping () -> Void) {
        let now = Date()
        if lastRun == nil {
            lastRun = now
            if options.leading {
                queue.async(execute: block)
            } else if options.trailing {
                scheduleTrailing(block, delay: interval)
            }
            return
        }

        guard let lastRun else {
            return
        }
        let elapsed = now.timeIntervalSince(lastRun)
        guard elapsed < interval else {
            self.lastRun = now
            workItem?.cancel()
            workItem = nil
            if options.leading {
                queue.async(execute: block)
            } else if options.trailing {
                scheduleTrailing(block, delay: interval)
            }
            return
        }

        if options.trailing {
            scheduleTrailing(block, delay: interval - elapsed)
        }
    }

    private func scheduleTrailing(_ block: @escaping () -> Void, delay: TimeInterval) {
        workItem?.cancel()
        workItem = DispatchWorkItem { [weak self] in
            self?.lastRun = Date()
            self?.workItem = nil
            block()
        }
        queue.asyncAfter(deadline: .now() + delay, execute: workItem!)
    }
}
