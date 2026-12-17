//
//  DispatchQueue+Additions.swift
//  MOSS
//

import Foundation

extension DispatchQueue {

    /// If current queue is main queue, execute the block. Else, schedules the block to main queue and synchronously wait for completion.
    public static func syncMain(flags: DispatchWorkItemFlags = [], execute work: @escaping @convention(block) () -> Void) {
        if isMain {
            work()
        } else {
            DispatchQueue.main.sync(flags: flags, execute: work)
        }
    }

    /// If current queue is main queue, execute the block. Else, schedules the block to main queue and asynchronously wait for completion.
    public static func asyncMain(group: DispatchGroup? = nil, qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], execute work: @escaping @convention(block) () -> Void) {
        if isMain {
            work()
        } else {
            DispatchQueue.main.async(group: group, qos: qos, flags: flags, execute: work)
        }
    }

    /// Get if current queue is main queue
    public static var isMain: Bool {
        return currentLabel == DispatchQueue.main.label
    }

    /// Get current queue label
    public static var currentLabel: String {
        return String(validatingUTF8: __dispatch_queue_get_label(nil)) ?? ""
    }
}
