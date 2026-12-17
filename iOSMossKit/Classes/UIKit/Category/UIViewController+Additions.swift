//
//  UIViewController+Additions.swift
//  MOSS
//

import UIKit

extension UIViewController {
    /// Close current view controller
    /// - Parameters:
    ///   - animated: animated true or false
    ///   - completion: Only vaild in presenting vc dismiss
    func close(animated: Bool, completion: (() -> Void)? = nil) {
        if let navigationController = self.navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: animated)
        } else if let presentingViewController = self.presentingViewController {
            presentingViewController.dismiss(animated: animated, completion: completion)
        } else {

        }
    }
}
