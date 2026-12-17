//
//  NSAttributedString+Additions.swift
//  MOSS
//

import Foundation

extension NSAttributedString {
    /// Converts an attributed string to RTFD data.
    func toRTFDData() -> Data? {
        let fullRange = NSRange(location: 0, length: self.length)

        do {
            // Convert the attributed string to RTFD data.
            let data = try self.data(from: fullRange, documentAttributes: [.documentType: NSAttributedString.DocumentType.rtfd])
            return data
        } catch {
            print("Error converting NSAttributedString to RTF: \(error)")
            return nil
        }
    }

    /// Creates an attributed string from RTFD data.
    static func fromRTFDData(_ data: Data) -> NSAttributedString? {
        do {
            let attributedString = try NSAttributedString(data: data,
                                                          options: [.documentType: NSAttributedString.DocumentType.rtfd],
                                                          documentAttributes: nil)
            return attributedString
        } catch {
            print("Error converting RTF data to NSAttributedString: \(error)")
            return nil
        }
    }
}
