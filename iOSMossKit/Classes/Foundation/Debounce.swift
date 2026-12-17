//
//  Debounce.swift
//  MOSS
//

import Foundation

/** Example

let debouncer = Debouncer(interval: 1.0)

func printMessage() {
    print("Message printed at \(Date())")
}

// Simulate rapid consecutive calls.
for _ in 1...10 {
    debouncer.debounce {
        printMessage()
    }
}

*/

/// Delays execution until the function has not been called again for the configured interval.

open class Debouncer {
    private var workItem: DispatchWorkItem?
    private let queue: DispatchQueue
    private let interval: TimeInterval

    public init(interval: TimeInterval, queue: DispatchQueue = DispatchQueue.main) {
        self.interval = interval
        self.queue = queue
    }

    public func debounce(_ block: @escaping () -> Void) {
        workItem?.cancel()
        workItem = DispatchWorkItem { block() }
        queue.asyncAfter(deadline: .now() + interval, execute: workItem!)
    }

    public func cancel() {
        workItem?.cancel()
        workItem = nil
    }
}
