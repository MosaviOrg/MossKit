//
//  UIView+HitTestEdgeInsets.swift
//  MOSS
//

import UIKit

public extension UIView {
    /// Get/Set view hitTest edgeInsets.
    var hitTestEdgeInsets: UIEdgeInsets {
        get {
            return oc_hitTestEdgeInsets
        }
        set {
            oc_hitTestEdgeInsets = newValue
        }
    }
}
