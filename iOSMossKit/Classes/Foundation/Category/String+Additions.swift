//
//  String+Additions.swift
//  MOSS
//

import Foundation

extension String {

    /// Return an UUID String.
    public static var uuid: String {
        return UUID().uuidString
    }

    // MARK: String

    /// The md5 string
    public var md5: String {
        guard let data = self.data(using: .utf8) else {
            return ""
        }
        return data.md5String
    }

    /// The sha256 String
    public var sha256: String {
        guard let data = self.data(using: .utf8) else {
            return ""
        }
        return data.sha256String
    }

    /// The String encoded according to base64.
    public var base64Encoded: String? {
        guard let data = self.data(using: .utf8), data.count > 0 else {
            return nil
        }
        return data.base64EncodedString()
    }

    /// The String decoded according to base64.
    public var base64Decoded: String? {
        guard let data = Data(base64Encoded: self), data.count > 0 else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    // MARK: Other
    /// The String which removes whitespace from self string.
    public var trimmed: String {
        return trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Remove string trailing whitespace and newline
    public var trimmingTrailing: String {
        let characterSet: CharacterSet = .whitespacesAndNewlines
        if let range = rangeOfCharacter(from: characterSet.inverted, options: .backwards) {
            return String(self[..<range.upperBound])
        }
        return ""
    }

    /// Replace string all newline to space
    public func replacingNewlinesWithSpaces() -> String {
        return self.replacingOccurrences(of: "\n", with: " ")
    }

    /// The String afrer URLEncoding.
    public var urlEncoded: String? {
        let escapeSet = CharacterSet(charactersIn: ":!*();@/&?+$,='")
        let characterSet = CharacterSet.urlQueryAllowed.subtracting(escapeSet)
        return addingPercentEncoding(withAllowedCharacters: characterSet)
    }

    /// The String after URLDecoding.
    public var urlDecoded: String? {
        let escape = replacingOccurrences(of: "+", with: "")
        return escape.removingPercentEncoding
    }

    /// The String contain numbers only or not
    public var containsNumberOnly: Bool {
        let notDigits = CharacterSet.decimalDigits.inverted
        return rangeOfCharacter(from: notDigits) == nil
    }

    /// Removes leading and trailing whitespace and newline characters from the text.
    /// Replaces newline characters in the middle with spaces.
    public func cleanAndReplaceNewlines() -> String {
        let text = self
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedText = trimmedText.replacingOccurrences(of: "\n", with: " ")
        return cleanedText
    }

    // MARK: Range
    /// The full range of self
    public var range: Range<Index> {
        return startIndex..<endIndex
    }

    /// The full NSRange of self
    public var nsRange: NSRange {
        return NSRange(startIndex..<endIndex, in: self)
    }

    /// Return range from NSRange
    public func range(from nsRange: NSRange) -> Range<Index>? {
        return Range(nsRange, in: self)
    }

    /// Return the NSRange type from the specified range
    public func nsRange<T>(from range: T) -> NSRange where T: RangeExpression, T.Bound == Index {
        return NSRange(range, in: self)
    }

    /// json string to dictionary
    public func convertToDictionary() -> [String: Any]? {
        if let data = self.data(using: .utf8) {
            do {
                return try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
            } catch {
                // do nothing
            }
        }
        return nil
    }

    /// json string to any object
    /// - Parameter encoded:
    /// - Returns:
    public func parse<T>(to encoded: T.Type) throws -> T where T: Decodable {
        guard let data = self.data(using: .utf8) else {
            throw NSError(domain: "String", code: 0, userInfo: ["parse": "Data is nil"])
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    /// mask string
    /// - Parameters:
    ///   - front: The number of leading characters to preserve.
    ///   - back: The number of trailing characters to preserve.
    ///   - mask: The replacement string inserted between the preserved characters.
    /// - Returns: A masked string, for example `01234567890` becomes `01234****67890`.
    public func maskString(front: Int = 5, back: Int = 5, mask: String = "****") -> String {
        guard self.count > front + back else { return self }

        let start = self.prefix(front)
        let end = self.suffix(back)

        return "\(start)\(mask)\(end)"
    }
}
