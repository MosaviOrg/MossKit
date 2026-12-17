//
//  AsyncOperation.swift
//  MossKitExtension
//

import Foundation

/// An asynchronous operation whose subclass calls `finish()` when its work ends.
open class AsyncOperation: Operation, @unchecked Sendable {
    enum State: String {
        case ready
        case executing
        case finished

        var key: String { "is" + rawValue.capitalized }
    }

    private let lock = NSLock()
    private var _state: State = .ready
    private var state: State {
        get { lock.withLock { _state } }
        set {
            let old = state
            willChangeValue(forKey: old.key)
            willChangeValue(forKey: newValue.key)
            lock.withLock { _state = newValue }
            didChangeValue(forKey: newValue.key)
            didChangeValue(forKey: old.key)
        }
    }

    public override init() {
        super.init()
    }

    public override var isAsynchronous: Bool { true }
    public override var isReady: Bool { super.isReady && state == .ready }
    public override var isExecuting: Bool { state == .executing }
    public override var isFinished: Bool { state == .finished }

    public override func start() {
        if isCancelled {
            finish()
            return
        }
        state = .executing
        main()
    }

    public func finish() {
        if isFinished {
            return
        }
        state = .finished
    }
}
