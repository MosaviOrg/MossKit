//
//  AESGCM.swift
//  MossKit
//

import CryptoKit
import Foundation

/// Errors produced by authenticated AES-GCM operations.
public enum AESGCMError: Error, Equatable, Sendable {
    /// AES keys must contain 16, 24, or 32 bytes.
    case invalidKeyLength(Int)
    /// CryptoKit could not seal the plaintext.
    case encryptionFailed
    /// The sealed data does not contain a valid combined AES-GCM box.
    case invalidSealedData
    /// Authentication failed, so no plaintext was returned.
    case authenticationFailed
}

/// Authenticated AES-GCM encryption backed by CryptoKit.
///
/// Sealed data uses CryptoKit's combined representation containing the nonce,
/// ciphertext, and authentication tag.
public enum AESGCM {
    /// Encrypts and authenticates plaintext with an automatically generated
    /// nonce.
    public static func seal(
        _ plaintext: Data,
        using key: Data,
        authenticating authenticatedData: Data = Data()
    ) throws -> Data {
        try validateKey(key)

        do {
            let sealedBox = try AES.GCM.seal(
                plaintext,
                using: SymmetricKey(data: key),
                authenticating: authenticatedData
            )
            guard let combined = sealedBox.combined else {
                throw AESGCMError.encryptionFailed
            }
            return combined
        } catch let error as AESGCMError {
            throw error
        } catch {
            throw AESGCMError.encryptionFailed
        }
    }

    /// Authenticates and decrypts a combined AES-GCM representation.
    public static func open(
        _ sealedData: Data,
        using key: Data,
        authenticating authenticatedData: Data = Data()
    ) throws -> Data {
        try validateKey(key)

        let sealedBox: AES.GCM.SealedBox
        do {
            sealedBox = try AES.GCM.SealedBox(combined: sealedData)
        } catch {
            throw AESGCMError.invalidSealedData
        }

        do {
            return try AES.GCM.open(
                sealedBox,
                using: SymmetricKey(data: key),
                authenticating: authenticatedData
            )
        } catch {
            throw AESGCMError.authenticationFailed
        }
    }

    private static func validateKey(_ key: Data) throws {
        guard [16, 24, 32].contains(key.count) else {
            throw AESGCMError.invalidKeyLength(key.count)
        }
    }
}
