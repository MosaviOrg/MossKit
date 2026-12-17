//
//  UIView+Additions.swift
//  MOSS
//

import UIKit

public extension UIView {
    // MARK: View frame
    var left: CGFloat {
        get { return frame.origin.x }
        set { frame.origin.x = newValue }
    }

    var top: CGFloat {
        get { return frame.origin.y }
        set { frame.origin.y = newValue }
    }

    var right: CGFloat {
        get { return frame.origin.x + frame.size.width }
        set { frame.origin.x = newValue - frame.size.width }
    }

    var bottom: CGFloat {
        get { return frame.origin.y + frame.size.height }
        set { frame.origin.y = newValue - frame.size.height }
    }

    var centerX: CGFloat {
        get { return center.x }
        set { center.x = newValue }
    }

    var centerY: CGFloat {
        get { return center.y }
        set { center.y = newValue }
    }

    var width: CGFloat {
        get { return frame.size.width }
        set { frame.size.width = newValue }
    }

    var height: CGFloat {
        get { return frame.size.height }
        set { frame.size.height = newValue }
    }

    var size: CGSize {
        get { return frame.size }
        set { frame.size = newValue }
    }

    var origin: CGPoint {
        get { return frame.origin }
        set { frame.origin = newValue }
    }

    /// Get/Set the X coordinate on the screen.
    var screenX: CGFloat {
        var x: CGFloat = self.left
        var view: UIView = self
        while let superview = view.superview {
            x += superview.left
            view = superview
        }
        return x
    }

    /// Get/Set the Y coordinate on the screen.
    var screenY: CGFloat {
        var y: CGFloat = self.top
        var view: UIView = self
        while let superview = view.superview {
            y += superview.top
            view = superview
        }
        return y
    }

    func removeAllSubviews() {
        self.subviews.forEach { $0.removeFromSuperview() }
    }

    /// Removes all subviews of the current view except those of the specified class type
    /// - Parameter className: The class name of the subviews to keep
    func removeAllSubviews(except className: String) {
        for subview in self.subviews {
            if let subviewClass = NSClassFromString(className), subview.isKind(of: subviewClass) {
                continue
            }
            subview.removeFromSuperview()
        }
    }

    /// Removes all subviews of the current view that are of the specified class type
    /// - Parameter className: The class name of the subviews to remove
    func removeSubviews(of className: String) {
        for subview in self.subviews {
            if let subviewClass = NSClassFromString(className), subview.isKind(of: subviewClass) {
                subview.removeFromSuperview()
            }
        }
    }

    func makeAllSubviewsTransparent() {
        self.backgroundColor = .clear

        for subview in self.subviews {
            subview.makeAllSubviewsTransparent()
        }
    }

    /// Get self responder's view controller
    func viewController() -> UIViewController? {
        var nextResponder: UIResponder? = self
        while let view = nextResponder {
            nextResponder = view.next
            if let viewController = nextResponder as? UIViewController {
                return viewController
            }
        }
        return nil
    }

    func navigationController() -> UINavigationController? {
        return viewController()?.navigationController
    }
}

public extension UIView {

    /// Create a snapshot, some layer doesn't support(EX CAEAGLLayer).
    func snapshotImage() -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(self.bounds.size, self.isOpaque, 0.0)
        if let context = UIGraphicsGetCurrentContext() {
            self.layer.render(in: context)
        }
        let snap = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return snap
    }

    /// Setup corner radius for UIVIew
    /// - Parameters:
    ///   - corners: corners
    ///   - radius: radius
    func roundCorners(corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(roundedRect: bounds,
                                byRoundingCorners: corners,
                                cornerRadii: .init(width: radius, height: radius))
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        layer.mask = mask
    }
}
