//
//  UIApplication+Additions.swift
//  MOSS
//

import UIKit

public extension UIApplication {
    static func memoryUsage() -> Int64 {
        var taskInfo = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        let kernReturn = withUnsafeMutablePointer(to: &taskInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(TASK_BASIC_INFO), $0, &count)
            }
        }
        if kernReturn != KERN_SUCCESS {
            return -1
        }
        return Int64(taskInfo.resident_size)
    }

    static func totalDiskSpace() -> NSNumber? {
        guard let attributes = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()) else { return nil }
        return attributes[.systemSize] as? NSNumber
    }

    static func freeDiskSpace() -> NSNumber? {
        guard let attributes = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()) else { return nil }
        return attributes[.systemFreeSize] as? NSNumber
    }

    static func appDisplayName() -> String? {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
    }

    static func platformName() -> String {
        return UIDevice.current.userInterfaceIdiom == .pad ? "ipad" : "iphone"
    }

    static func versionName() -> String? {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }

    /// Checks whether the current app version meets the requirement. A `nil` or empty requirement is compatible.
    static func isCurrentVersion(atLeast requiredVersion: String?) -> Bool {
        guard let requiredVersion, !requiredVersion.isEmpty else {
            return true
        }
        let currentVersion = versionName() ?? "0.0.0"
        return currentVersion.compare(requiredVersion, options: .numeric) != .orderedAscending
    }

    static func bundleVersion() -> String? {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
    }

    static func appName() -> String? {
        return Bundle.main.object(forInfoDictionaryKey: "AppName") as? String
    }

    static func bundleIdentifier() -> String? {
        return Bundle.main.bundleIdentifier
    }

    @available(iOSApplicationExtension, unavailable)
    static func mainWindow() -> UIWindow? {
        var window: UIWindow?
        if let delegate = UIApplication.shared.delegate as? UIApplicationDelegate,
           let _window = delegate.window {
            window = _window
        }
        if window == nil {
            window = UIApplication.shared.keyWindow
        }
        if window == nil {
            window = UIApplication.shared.windows.first
        }
        return window
    }

    @available(iOSApplicationExtension, unavailable)
    static func rootVC() -> UIViewController? {
        return mainWindow()?.rootViewController
    }

    @available(iOSApplicationExtension, unavailable)
    static func openSettingsURL() {
        if let openURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(openURL, options: [:], completionHandler: nil)
        }
    }
}
