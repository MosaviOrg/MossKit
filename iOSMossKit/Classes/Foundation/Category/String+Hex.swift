//
//  String+Hex.swift
//  MOSS
//

import Foundation

public extension String {

    /// The hexadecimal data representation of the `String`.
    ///
    /// For example, given a `String` "8F31", the result would be a `Data` of `0x8F31.` It does not convert each character to its Unicode representation.
    ///
    /// > Note: This function will fail and return nil if any character in the `String` is not in the set 0-9, a-f or A-F.
    var hexDecoded: Data? {
        let digits = Array(utf8)
        guard digits.count.isMultiple(of: 2) else { return nil }

        var data = Data(capacity: digits.count / 2)
        var index = digits.startIndex
        while index < digits.endIndex {
            guard let high = Self.hexValue(of: digits[index]),
                  let low = Self.hexValue(of: digits[index + 1]) else {
                return nil
            }
            data.append(high << 4 | low)
            index += 2
        }
        return data
    }

    /// The value of a single ASCII hexadecimal digit, or `nil` if `digit` is not one.
    private static func hexValue(of digit: UInt8) -> UInt8? {
        switch digit {
        case UInt8(ascii: "0")...UInt8(ascii: "9"):
            return digit - UInt8(ascii: "0")
        case UInt8(ascii: "a")...UInt8(ascii: "f"):
            return digit - UInt8(ascii: "a") + 10
        case UInt8(ascii: "A")...UInt8(ascii: "F"):
            return digit - UInt8(ascii: "A") + 10
        default:
            return nil
        }
    }

    var isValidHexadecimal: Bool {
        let regex = "^[0-9a-fA-F]+$"
        return range(of: regex, options: .regularExpression) != nil
    }

    func decoded(using encoding: String.Encoding = .utf8) -> String? {
        guard let hexData = hexDecoded else {
            return nil
        }
        return String(data: hexData, encoding: encoding)
    }
}
