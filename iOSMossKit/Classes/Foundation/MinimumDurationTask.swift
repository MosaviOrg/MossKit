//
//  MinimumDurationTask.swift
//  MossKitExtension
//

import Foundation

/// Runs an asynchronous block and waits for the minimum duration before returning or throwing.
/// - Parameters:
///   - duration: The minimum duration in seconds. Defaults to two seconds.
///   - block: The asynchronous operation to perform.
/// - Returns: The block's result.
@discardableResult
public func performWithMinimumDuration<T>(
    _ duration: TimeInterval = 2.0,
    block: () async throws -> T
) async rethrows -> T {
    let startTime = Date()
    do {
        let result = try await block()
        await waitForRemainingDuration(duration, since: startTime)
        return result
    } catch {
        await waitForRemainingDuration(duration, since: startTime)
        throw error
    }
}

private func waitForRemainingDuration(_ duration: TimeInterval, since startTime: Date) async {
    let remainingDuration = duration - Date().timeIntervalSince(startTime)
    guard remainingDuration > 0 else {
        return
    }
    try? await Task.sleep(nanoseconds: UInt64(remainingDuration * 1_000_000_000))
}
