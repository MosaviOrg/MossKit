//
//  AESCBC.swift
//  MossKit
//

import CommonCrypto
import Foundation

/// Errors produced by AES-CBC operations.
public enum AESCBCError: Error, Equatable, Sendable {
    /// AES keys must contain 16, 24, or 32 bytes.
    case invalidKeyLength(Int)
    /// AES-CBC initialization vectors must contain exactly 16 bytes.
    case invalidInitializationVectorLength(Int)
    /// AES-CBC ciphertext must contain one or more complete blocks.
    case invalidCiphertextLength(Int)
    /// CommonCrypto could not encrypt the plaintext.
    case encryptionFailed(status: Int32)
    /// CommonCrypto could not decrypt the ciphertext.
    case decryptionFailed(status: Int32)
}

/// AES-CBC encryption for compatibility with protocols that require it.
///
/// AES-CBC does not authenticate ciphertext. Prefer `AESGCM` for new
/// protocols. Callers must provide integrity protection at the protocol layer.
public enum AESCBC {
    /// The required AES-CBC initialization-vector size.
    public static let initializationVectorSize = kCCBlockSizeAES128

    /// AES-CBC ciphertext and its initialization vector.
    public struct SealedBox: Equatable, Sendable {
        public let ciphertext: Data
        public let initializationVector: Data

        public init(
            ciphertext: Data,
            initializationVector: Data
        ) {
            self.ciphertext = ciphertext
            self.initializationVector = initializationVector
        }
    }

    /// Encrypts plaintext using a cryptographically secure random IV.
    public static func seal(
        _ plaintext: Data,
        using key: Data
    ) throws -> SealedBox {
        let initializationVector = try SecureRandom.data(
            count: initializationVectorSize
        )
        return try seal(
            plaintext,
            using: key,
            initializationVector: initializationVector
        )
    }

    /// Encrypts plaintext using an explicit IV.
    public static func seal(
        _ plaintext: Data,
        using key: Data,
        initializationVector: Data
    ) throws -> SealedBox {
        SealedBox(
            ciphertext: try encrypt(
                plaintext,
                using: key,
                initializationVector: initializationVector
            ),
            initializationVector: initializationVector
        )
    }

    /// Decrypts an AES-CBC sealed box.
    public static func open(
        _ sealedBox: SealedBox,
        using key: Data
    ) throws -> Data {
        try decrypt(
            sealedBox.ciphertext,
            using: key,
            initializationVector: sealedBox.initializationVector
        )
    }

    /// Encrypts plaintext with AES-CBC and PKCS#7 padding.
    public static func encrypt(
        _ plaintext: Data,
        using key: Data,
        initializationVector: Data
    ) throws -> Data {
        try validateKey(key)
        try validateInitializationVector(initializationVector)

        return try crypt(
            operation: CCOperation(kCCEncrypt),
            input: plaintext,
            key: key,
            initializationVector: initializationVector
        )
    }

    /// Decrypts AES-CBC ciphertext with PKCS#7 padding.
    public static func decrypt(
        _ ciphertext: Data,
        using key: Data,
        initializationVector: Data
    ) throws -> Data {
        try validateKey(key)
        try validateInitializationVector(initializationVector)
        guard !ciphertext.isEmpty,
              ciphertext.count.isMultiple(of: initializationVectorSize)
        else {
            throw AESCBCError.invalidCiphertextLength(ciphertext.count)
        }

        return try crypt(
            operation: CCOperation(kCCDecrypt),
            input: ciphertext,
            key: key,
            initializationVector: initializationVector
        )
    }

    private static func crypt(
        operation: CCOperation,
        input: Data,
        key: Data,
        initializationVector: Data
    ) throws -> Data {
        let outputCapacity = input.count + initializationVectorSize
        var output = Data(count: outputCapacity)
        var outputLength = 0

        let status = output.withUnsafeMutableBytes { outputBytes in
            input.withUnsafeBytes { inputBytes in
                key.withUnsafeBytes { keyBytes in
                    initializationVector.withUnsafeBytes { ivBytes in
                        CCCrypt(
                            operation,
                            CCAlgorithm(kCCAlgorithmAES),
                            CCOptions(kCCOptionPKCS7Padding),
                            keyBytes.baseAddress,
                            key.count,
                            ivBytes.baseAddress,
                            inputBytes.baseAddress,
                            input.count,
                            outputBytes.baseAddress,
                            outputCapacity,
                            &outputLength
                        )
                    }
                }
            }
        }

        guard status == kCCSuccess else {
            if operation == CCOperation(kCCEncrypt) {
                throw AESCBCError.encryptionFailed(status: status)
            }
            throw AESCBCError.decryptionFailed(status: status)
        }

        output.removeSubrange(outputLength..<output.count)
        return output
    }

    private static func validateKey(_ key: Data) throws {
        guard [kCCKeySizeAES128, kCCKeySizeAES192, kCCKeySizeAES256]
            .contains(key.count)
        else {
            throw AESCBCError.invalidKeyLength(key.count)
        }
    }

    private static func validateInitializationVector(
        _ initializationVector: Data
    ) throws {
        guard initializationVector.count == initializationVectorSize else {
            throw AESCBCError.invalidInitializationVectorLength(
                initializationVector.count
            )
        }
    }
}
