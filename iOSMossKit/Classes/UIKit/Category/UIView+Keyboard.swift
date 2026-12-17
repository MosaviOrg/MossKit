//
//  UIView+Keyboard.swift
//  MossKit
//

import UIKit

public extension UIView {
    private static var keyboardDismissTapKey: UInt8 = 0
    private static var keyboardDismissDelegateKey: UInt8 = 0

    private final class KeyboardDismissTapDelegate:
        NSObject,
        UIGestureRecognizerDelegate
    {
        weak var hostView: UIView?
        var excludedViews: [UIView] = []

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldReceive touch: UITouch
        ) -> Bool {
            guard let hostView else { return true }
            let pointInHost = touch.location(in: hostView)
            for excludedView in excludedViews where !excludedView.isHidden {
                let rectInHost = excludedView.convert(
                    excludedView.bounds,
                    to: hostView
                )
                if rectInHost.contains(pointInHost) {
                    return false
                }
            }
            return true
        }
    }

    /// Enables tap-to-dismiss keyboard behavior for the current view.
    /// - Parameter excludedViews: Views whose touch areas should be ignored.
    func enableTapToDismissKeyboard(excluding excludedViews: [UIView] = []) {
        let tap: UITapGestureRecognizer
        if let existed = objc_getAssociatedObject(
            self,
            &Self.keyboardDismissTapKey
        ) as? UITapGestureRecognizer {
            tap = existed
        } else {
            tap = UITapGestureRecognizer(
                target: self,
                action: #selector(ms_dismissKeyboardByTap)
            )
            tap.cancelsTouchesInView = false
            addGestureRecognizer(tap)
            objc_setAssociatedObject(
                self,
                &Self.keyboardDismissTapKey,
                tap,
                .OBJC_ASSOCIATION_RETAIN_NONATOMIC
            )
        }

        let delegateProxy: KeyboardDismissTapDelegate
        if let existed = objc_getAssociatedObject(
            self,
            &Self.keyboardDismissDelegateKey
        ) as? KeyboardDismissTapDelegate {
            delegateProxy = existed
        } else {
            delegateProxy = KeyboardDismissTapDelegate()
            delegateProxy.hostView = self
            objc_setAssociatedObject(
                self,
                &Self.keyboardDismissDelegateKey,
                delegateProxy,
                .OBJC_ASSOCIATION_RETAIN_NONATOMIC
            )
        }
        delegateProxy.excludedViews = excludedViews
        tap.delegate = delegateProxy
    }

    @objc
    private func ms_dismissKeyboardByTap() {
        endEditing(true)
    }
}
