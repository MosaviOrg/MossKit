//
//  UIKitTool.swift
//  MOSS
//

import UIKit

@available(iOSApplicationExtension, unavailable)
public var SAFE_AREA_INSETS: UIEdgeInsets {
    if Thread.isMainThread {
        return UIApplication.mainWindow()?.safeAreaInsets ?? UIEdgeInsets()
    } else {
        var insets = UIEdgeInsets()
        DispatchQueue.main.sync {
            insets = UIApplication.mainWindow()?.safeAreaInsets ?? UIEdgeInsets()
        }
        return insets
    }
}

public let NAVI_BAR_HEIGHT = 44.0

@available(iOSApplicationExtension, unavailable)
public var SCREEN_SIZE: CGSize {
    if Thread.isMainThread {
        return UIApplication.mainWindow()?.size ?? UIScreen.main.bounds.size
    } else {
        var size = CGSize.zero
        DispatchQueue.main.sync {
            size = UIApplication.mainWindow()?.size ?? UIScreen.main.bounds.size
        }
        return size
    }
}

@available(iOSApplicationExtension, unavailable)
public let SCREEN_WIDTH = SCREEN_SIZE.width
@available(iOSApplicationExtension, unavailable)
public let SCREEN_HEIGHT = SCREEN_SIZE.height

/// Returns localized text configured in the app's localization resources.
/// - Parameters:
///   - key: Key
///   - table: xcstring file name, such as **StartUp**
/// - Returns: Localize String from key
public func LocalizedString(_ key: String, table: String) -> String {
    return String(localized: String.LocalizationValue(key), table: table)
}
