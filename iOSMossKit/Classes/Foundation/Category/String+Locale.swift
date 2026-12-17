//
//  String+Locale.swift
//  MOSS
//

import Foundation

public extension String {
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }

    /// Formats a localized string using standard placeholders such as `%@`, `%d`, and `%f`.
    /// - Parameter arguments: Values conforming to `CVarArg`.
    /// - Returns: The formatted localized string.
    func localizedFormat(_ arguments: CVarArg...) -> String {
        let format = self.localized
        return withVaList(arguments) { pointer in
            return NSString(format: format, arguments: pointer) as String
        }
    }

    /// Get string first Character latin letter
    /// - Returns: Range is [A-Z], maybe nil
    func firstLatinLetter() -> String? {
        let text = self as NSString

        let mutableString = NSMutableString(string: text) as CFMutableString
        if CFStringTransform(mutableString, nil, kCFStringTransformToLatin, false),
           CFStringTransform(mutableString, nil, kCFStringTransformStripDiacritics, false) {
            let _string = mutableString as String
            if let firstLetter = _string.first, firstLetter.isLetter {
                return String(firstLetter).uppercased()
            }
        }

        return nil
    }

    /// Tansform string to latin letter
    /// - Returns: Latin string, maybe nil
    func latinString() -> String? {
        let text = self as NSString

        let mutableString = NSMutableString(string: text) as CFMutableString
        if CFStringTransform(mutableString, nil, kCFStringTransformToLatin, false),
           CFStringTransform(mutableString, nil, kCFStringTransformStripDiacritics, false) {
            let _string = mutableString as String
            return _string.uppercased()
        }

        return nil
    }
}
