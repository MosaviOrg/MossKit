//
//  UIColor+Additions.swift
//  MOSS
//

import UIKit

public extension UIColor {
    /// Get the color in dark mode
    /// eg: UIColor.textColorSecondary.darkModeVariant -> #FFFFFF
    var darkModeVariant: UIColor {
        return self.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
    }

    /// Get the color in light mode
    var lightModeVariant: UIColor {
        return self.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
    }

    static func randomColor() -> UIColor {
        let randomRed = CGFloat.random(in: 0...1)
        let randomGreen = CGFloat.random(in: 0...1)
        let randomBlue = CGFloat.random(in: 0...1)
        return UIColor(red: randomRed, green: randomGreen, blue: randomBlue, alpha: 1.0)
    }

    /// Build UIColor from hexString, such as '#', '0x', '0X', or no prefix
    /// - Parameters:
    ///   - string: string length must be 3 6 8
    static func color(hexString string: String, alpha: CGFloat = 1.0) -> UIColor {
        // Remove the prefix
        let string = string.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        var hexString: String
        if string.hasPrefix("0x") {
            hexString = String(string.dropFirst(2))
        } else if string.hasPrefix("#") {
            hexString = String(string.dropFirst(1))
        } else {
            hexString = string
        }

        switch hexString.count {
        case 3:
            hexString = hexString.reduce(into: "") { $0.append($1); $0.append($1) }
        case 6:
            break
        case 8:
            break
        default:
            assert(false, "Color String \(hexString) should be 3 or 6 characters")
            return .clear
        }
        let scanner = Scanner(string: hexString)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)
        if hexString.count != 8 {
            return color(rgb: value, alpha: alpha)
        } else {
            return color(rgba: value)
        }
    }

    static func color(rgb: UInt64, alpha: CGFloat = 1) -> UIColor {
        return UIColor(
            red: CGFloat((rgb & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgb & 0xFF00) >> 8) / 255.0,
            blue: CGFloat(rgb & 0xFF) / 255.0,
            alpha: alpha
        )
    }

    static func color(rgba: UInt64) -> UIColor {
        return UIColor(
            red: CGFloat((rgba & 0xFF000000) >> 24) / 255.0,
            green: CGFloat((rgba & 0xFF0000) >> 16) / 255.0,
            blue: CGFloat((rgba & 0xFF00) >> 8) / 255.0,
            alpha: CGFloat(rgba & 0xFF) / 255.0
        )
    }
}
