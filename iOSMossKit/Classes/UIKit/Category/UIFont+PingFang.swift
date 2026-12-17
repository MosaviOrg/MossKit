//
//  UIFont+PingFang.swift
//  MOSS
//

import UIKit

public enum FontWeightType: Int {
    case ultraLight
    case thin
    case light
    case regular
    case medium
    case semibold
    case bold
    case heavy
    case black
}

public extension UIFont {
    static func pingFang(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        let fontName: String
        switch weight {
        case .semibold:
            fontName = "PingFangSC-Semibold"
        case .medium:
            fontName = "PingFangSC-Medium"
        case .regular:
            fontName = "PingFangSC-Regular"
        case .light:
            fontName = "PingFangSC-Light"
        case .thin:
            fontName = "PingFangSC-Thin"
        default:
            fontName = "PingFangSC-Ultralight"
        }
        return UIFont(name: fontName, size: fontSize)!
    }

    static func pingFang(ofSize fontSize: CGFloat, weightType: FontWeightType) -> UIFont {
        let weight: UIFont.Weight
        switch weightType {
        case .ultraLight:
            weight = .ultraLight
        case .thin:
            weight = .thin
        case .light:
            weight = .light
        case .regular:
            weight = .regular
        case .medium:
            weight = .medium
        case .semibold:
            weight = .semibold
        case .bold:
            weight = .bold
        case .heavy:
            weight = .heavy
        case .black:
            weight = .black
        }
        return pingFang(ofSize: fontSize, weight: weight)
    }

    static func pingFangUltraLight(ofSize fontSize: CGFloat) -> UIFont {
        return pingFang(ofSize: fontSize, weightType: .ultraLight)
    }

    static func pingFangThin(ofSize fontSize: CGFloat) -> UIFont {
        return pingFang(ofSize: fontSize, weightType: .thin)
    }

    static func pingFangLight(ofSize fontSize: CGFloat) -> UIFont {
        return pingFang(ofSize: fontSize, weightType: .light)
    }

    static func pingFangRegular(ofSize fontSize: CGFloat) -> UIFont {
        return pingFang(ofSize: fontSize, weightType: .regular)
    }

    static func pingFangMedium(ofSize fontSize: CGFloat) -> UIFont {
        return pingFang(ofSize: fontSize, weightType: .medium)
    }

    static func pingFangSemibold(ofSize fontSize: CGFloat) -> UIFont {
        return pingFang(ofSize: fontSize, weightType: .semibold)
    }
}
