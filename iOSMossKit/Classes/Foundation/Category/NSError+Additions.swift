//
//  NSError+Additions.swift
//  MOSS
//

import Foundation

extension NSError {
    public static func unknownError(_ text: String? = nil) -> NSError {
        return NSError(domain: "com.moss", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown error occurred: \(text ?? "")"])
    }
}
