//
//  UIWindow+Additions.swift
//  MOSS
//

import UIKit

public extension UIWindow {
    @available(iOSApplicationExtension, unavailable)
    static var keyWindow: UIWindow? {
        let scenes = UIApplication.shared.connectedScenes.filter { scene in
            scene.activationState == .foregroundActive || scene.activationState == .foregroundInactive
        }

        let windows = scenes.compactMap { scene in
            scene as? UIWindowScene
        }.flatMap { scene in
            scene.windows
        }

        return windows.first { window in
            window.isKeyWindow
        }
    }
}
