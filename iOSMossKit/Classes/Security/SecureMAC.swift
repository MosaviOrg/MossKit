//
//  SecureMAC.swift
//  MossKit
//

import CryptoKit
import Foundation

/// Message authentication code helpers backed by CryptoKit.
public enum SecureMAC {
    /// Computes an HMAC-SHA256 authentication code for `data`.
    public static func hmacSHA256(
        _ data: Data,
        using key: Data
    ) -> Data {
        let authenticationCode = HMAC<SHA256>.authenticationCode(
            for: data,
            using: SymmetricKey(data: key)
        )
        return Data(authenticationCode)
    }

    /// Computes a lowercase hexadecimal HMAC-SHA256 authentication code.
    public static func hmacSHA256Hex(
        _ data: Data,
        using key: Data
    ) -> String {
        hmacSHA256(data, using: key)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
