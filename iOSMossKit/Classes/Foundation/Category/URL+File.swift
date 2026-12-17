//
//  URL+File.swift
//  MOSS
//

import Foundation

enum FileURLError: Error {
    case invalidURL
}

public extension URL {

    /// Get local file hash string, maybe failed
    /// - Returns: Hash String
    func hashOfFile() throws -> String? {
        guard self.isFileURL else {
            throw FileURLError.invalidURL
        }
        return try SecureHash.sha256Hex(fileAt: self)
    }
}
