//
//  ActionTextBuilder.swift
//  MossKitExtension
//

import Foundation

/// Builds text from a template and records its action range without interpreting placeholders in inserted values.
public struct ActionTextBuilder {
    public struct TextWithRange {
        public let text: String
        public let actionRange: NSRange?

        public init(text: String, actionRange: NSRange?) {
            self.text = text
            self.actionRange = actionRange
        }
    }

    /// - Parameters:
    ///   - templateText: The text template containing `%@` placeholders.
    ///   - actionText: The action text to insert once.
    ///   - prefixText: Values for placeholders before the action.
    ///   - suffixText: Values for placeholders after the action.
    /// - Returns: The final text and its UTF-16 action range.
    public static func build(
        templateText: String,
        actionText: String,
        prefixText: [String] = [],
        suffixText: [String] = []
    ) -> TextWithRange {
        var result = ""
        var prefixIndex = 0
        var suffixIndex = 0
        var isActionInserted = false
        var actionRange: NSRange?

        let parts = templateText.components(separatedBy: "%@")

        parts.forEach { part in
            result += part

            // Fill the placeholders preceding the action first.
            if prefixIndex < prefixText.count {
                result += prefixText[prefixIndex]
                prefixIndex += 1
                return
            }

            // Insert the action once after the prefix values.
            if !isActionInserted {
                let prefixStringLength = NSString(string: result).length
                let actionStringLength = NSString(string: actionText).length
                actionRange = NSRange(location: prefixStringLength, length: actionStringLength)

                result += actionText
                isActionInserted = true
                return
            }

            // Fill the remaining placeholders with suffix values.
            if suffixIndex < suffixText.count {
                result += suffixText[suffixIndex]
                suffixIndex += 1
                return
            }

            // Preserve unmatched placeholders when fewer values were provided.
            if part != parts.last {
                result += "%@"
            }
        }

        return .init(text: result, actionRange: actionRange)
    }
}
