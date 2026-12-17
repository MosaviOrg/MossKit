//
//  Responder.swift
//  MOSS
//

import UIKit

/// Responder convenient function for view or vc
@available(iOSApplicationExtension, unavailable)
public struct Responder {

    /// Top viewController of current root viewController
    public static var topViewController: UIViewController? {
        guard let rootVC = UIWindow.keyWindow?.rootViewController else { return nil }
        return topViewController(for: rootVC)
    }

    /// Top NavigationController of current top viewController
    public static var topNavigationController: UINavigationController? {
        guard let topVC = topViewController else { return nil }
        return topNavigationController(for: topVC)
    }

    /// topViewController's view
    public static var topView: UIView? {
        return topViewController?.view
    }

    /// Find navigation vc of responder
    /// - Parameter responder: view or vc
    /// - Returns: responder's navigation vc or topViewController's navigation vc
    public static func topNavigationController(for responder: UIResponder) -> UINavigationController? {
        guard let topVC = topViewController(for: responder) else { return nil }
        return topVC as? UINavigationController ?? topVC.navigationController
    }

    public static func topViewController(for vc: UIViewController) -> UIViewController? {
        if let navVC = vc as? UINavigationController,
           let lastVC = navVC.viewControllers.last {
            return topViewController(for: lastVC)
        } else if let barVC = vc as? UITabBarController,
                  let selectedVC = barVC.selectedViewController {
            return topViewController(for: selectedVC)
        } else if let presentedVC = vc.presentedViewController {
            return topViewController(for: presentedVC)
        } else if let lastChildrenVC =  vc.children.last {
            return topViewController(for: lastChildrenVC)
        } else {
            return vc
        }
    }

    public static func topViewController(for view: UIView) -> UIViewController? {
        if let viewVC = view.viewController() {
            return topViewController(for: viewVC)
        }
        if let rootVC = UIWindow.keyWindow?.rootViewController {
            return topViewController(for: rootVC)
        }
        return nil
    }

    public static func topViewController(for responder: UIResponder) -> UIViewController? {
        if let vc = responder as? UIViewController {
            return topViewController(for: vc)
        } else if let view = responder as? UIView {
            return topViewController(for: view)
        } else {
            return topViewController
        }
    }
}
