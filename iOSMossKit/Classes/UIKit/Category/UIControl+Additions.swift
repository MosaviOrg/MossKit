//
//  UIControl+Additions.swift
//  MOSS
//

import UIKit

public typealias UIControlBlock = (UIControl) -> Void
class UIControlBlockTarget: NSObject {
    var block: UIControlBlock?
    var events: UIControl.Event
    init(block: UIControlBlock? = nil, events: UIControl.Event) {
        self.block = block
        self.events = events
    }

    @objc func invoke(sender: UIControl) {
        block?(sender)
    }
}

private var blockKey: UInt8 = 0
public extension UIControl {
    private var blockTargets: [UIControlBlockTarget] {
        get {
            guard let targets = objc_getAssociatedObject(self, &blockKey) as? [UIControlBlockTarget] else {
                let targets = [UIControlBlockTarget]()
                objc_setAssociatedObject(self, &blockKey, targets, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                return targets
            }
            return targets
        }
        set {
            objc_setAssociatedObject(self, &blockKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// Adds a closure-based event handler to the control.
    /// - Parameters:
    ///   - events: nullable, default is touchUpInside
    ///   - block: UIControlBlock
    func addActionBlock(for events: UIControl.Event = .touchUpInside, block: @escaping UIControlBlock) {
        let target = UIControlBlockTarget(block: block, events: events)
        addTarget(target, action: #selector(UIControlBlockTarget.invoke(sender:)), for: events)
        blockTargets.append(target)
    }

    /// Removes closure-based handlers for the specified events.
    func removeActionBlock(for events: UIControl.Event) {
        var removes = [UIControlBlockTarget]()
        for target in blockTargets {
            // Check whether the target handles any of the specified events.
            if target.events.contains(events) {
                // Remove the requested events and detach the target when no events remain.
                let newEvents = target.events.subtracting(events)
                if newEvents.isEmpty {
                    removeTarget(target, action: #selector(UIControlBlockTarget.invoke(sender:)), for: events)
                    removes.append(target)
                } else {
                    // Update the target's event set and register the action again.
                    removeTarget(target, action: #selector(UIControlBlockTarget.invoke(sender:)), for: target.events)
                    target.events = newEvents
                    addTarget(target, action: #selector(UIControlBlockTarget.invoke(sender:)), for: target.events)
                }
            } else {}
        }

        blockTargets.removeAll(where: { target in
            removes.contains(target)
        })
    }
}
