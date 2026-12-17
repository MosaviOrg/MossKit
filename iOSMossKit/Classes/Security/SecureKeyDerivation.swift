//
//  SecureKeyDerivation.swift
//  MossKit
//

import CryptoKit
import Foundation

/// Errors produced by cryptographic key-derivation operations.
public enum SecureKeyDerivationError: Error, Equatable, Sendable {
    /// HKDF-SHA256 output must contain between 1 and 8,160 bytes.
    case invalidOutputByteCount(Int)
}

/// Cryptographic key-derivation helpers backed by CryptoKit.
public enum SecureKeyDerivation {
    /// Derives key material using HKDF-SHA256 as defined by RFC 5869.
    ///
    /// - Parameters:
    ///   - inputKeyMaterial: The source keying material.
    ///   - salt: Optional non-secret random salt.
    ///   - info: Optional application-specific context.
    ///   - outputByteCount: The requested output length from 1 through 8,160.
    /// - Returns: Derived key material with exactly `outputByteCount` bytes.
    /// - Throws: `SecureKeyDerivationError.invalidOutputByteCount` when the
    ///   requested length is outside the RFC 5869 limit for SHA-256.
    public static func hkdfSHA256(
        inputKeyMaterial: Data,
        salt: Data = Data(),
        info: Data = Data(),
        outputByteCount: Int
    ) throws -> Data {
        let maximumOutputByteCount = 255 * 32
        guard (1...maximumOutputByteCount).contains(outputByteCount) else {
            throw SecureKeyDerivationError.invalidOutputByteCount(
                outputByteCount
            )
        }

        let derivedKey = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: inputKeyMaterial),
            salt: salt,
            info: info,
            outputByteCount: outputByteCount
        )
        return derivedKey.withUnsafeBytes { Data($0) }
    }
}
