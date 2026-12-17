//
//  Encodable+Additions.swift
//  MOSS
//

import Foundation

public extension Encodable {
    /// use JSONEncoder encode the dictionary to json string, if failed return nil
    /// - Returns:
    public func toJsonString() -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes, .sortedKeys]

        guard let jsonData = try? encoder.encode(self) else {
            return nil
        }

        let jsonString = String(data: jsonData, encoding: .utf8)
        return jsonString
    }

    /// Converts an encodable value to a dictionary.
    func toDictionary() -> [String: Any]? {
        guard let data = try? JSONEncoder().encode(self) else {
            return nil
        }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }
}
