//
//  Data+Additions.swift
//  MOSS
//
import CommonCrypto
import Foundation

public extension Data {

    /// The md5 string of data
    var md5String: String {
        var md5 = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
        withUnsafeBytes { bytes in
            _ = CC_MD5(bytes.baseAddress, CC_LONG(count), &md5)
        }
        return md5.map { String(format: "%02hhx", $0) }.joined()
    }

    /// The lowercase hexadecimal SHA-256 digest.
    var sha256String: String {
        SecureHash.sha256Hex(self)
    }

    /// The SHA-256 digest of the data.
    var sha256: Data {
        SecureHash.sha256(self)
    }

    /// Decodes the data into a specified Decodable type.
    /// - Parameter type: The type to decode the data into.
    /// - Throws: An error if decoding fails.
    /// - Returns: An instance of the specified type.
    func jsonDecode<T: Decodable>(_ type: T.Type) throws -> T {
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: self)
    }

    /// Decodes the data into a specified Decodable type using type inference.
    /// - Throws: An error if decoding fails.
    /// - Returns: An instance of the inferred type.
    func jsonDecode<T: Decodable>() throws -> T {
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: self)
    }
}
