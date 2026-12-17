//
//  UIDevice+Additions.swift
//  MOSS
//

import UIKit

public extension UIDevice {

    /// Check if the current device is an iPad
    static var isIPad: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }

    /// Enum to represent screen size types
    enum ScreenSizeType {
        case small   // 375 points and below (e.g., iPhone SE, iPhone 8)
        case medium  // Greater than 375 points, typically iPhones with larger screens
        case large   // iPads
    }

    /// Determine the screen size type based on screen width
    static var screenSizeType: ScreenSizeType {
        let screenWidth = UIScreen.main.bounds.width

        if UIDevice.isIPad {
            return .large
        } else if screenWidth <= 375 {
            return .small
        } else {
            return .medium
        }
    }

    // like as "iPhone15,2"
    static func deviceModelName() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machine = withUnsafePointer(to: &systemInfo.machine.0) { ptr in
            return String(cString: ptr)
        }
        return machine
    }

    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    static var isMac: Bool {
        return ProcessInfo.processInfo.isiOSAppOnMac
    }

    class var onePixel: CGFloat {
        let scale = UIScreen.main.scale
        if scale == 1 {
            return 1.0
        } else if scale == 3 {
            return 1.0 / 3.0
        } else {
            return 0.5
        }
    }
}
