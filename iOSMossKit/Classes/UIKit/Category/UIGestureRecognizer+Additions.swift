//
//  UIGestureRecognizer+Additions.swift
//  MOSS
//

import UIKit

public typealias UIGestureRecognizerBlock = (Any) -> Void
class UIGestureRecognizerBlockTarget {
    var block: UIGestureRecognizerBlock?

    init(block: UIGestureRecognizerBlock? = nil) {
        self.block = block
    }

    @objc func invoke(sender: Any) {
        block?(sender)
    }
}

private var blockKey: UInt8 = 0
public extension UIGestureRecognizer {

    @discardableResult
    /// Init gesture by action block
    class func gestureRecognizer(withActionBlock block: @escaping UIGestureRecognizerBlock) -> Self {
        let gesture = self.init()
        gesture.addActionBlock(block)
        return gesture
    }

    /// Add action block
    func addActionBlock(_ block: @escaping UIGestureRecognizerBlock) {
        let target = UIGestureRecognizerBlockTarget(block: block)
        addTarget(target, action: #selector(UIGestureRecognizerBlockTarget.invoke(sender:)))
        var targets = blockTargets
        targets.append(target)
        blockTargets = targets
    }

    func removeAllActionBlocks() {
        var targets = blockTargets
        for target in targets {
            removeTarget(target, action: #selector(UIGestureRecognizerBlockTarget.invoke(sender:)))
        }
        targets.removeAll()
        blockTargets = targets
    }

    private var blockTargets: [UIGestureRecognizerBlockTarget] {
        get {
            guard let targets = objc_getAssociatedObject(self, &blockKey) as? [UIGestureRecognizerBlockTarget] else {
                let targets = [UIGestureRecognizerBlockTarget]()
                objc_setAssociatedObject(self, &blockKey, targets, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                return targets
            }
            return targets
        }
        set {
            objc_setAssociatedObject(self, &blockKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}
