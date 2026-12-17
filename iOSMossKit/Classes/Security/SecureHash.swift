//
//  SecureHash.swift
//  MossKit
//

import CryptoKit
import Foundation

/// Errors produced by cryptographic hashing operations.
public enum SecureHashError: Error, Equatable, Sendable {
    /// File hashing requires a local file URL.
    case invalidFileURL
    /// The streaming read buffer must contain at least one byte.
    case invalidBufferSize(Int)
}

/// Cryptographic hashing helpers backed by CryptoKit.
public enum SecureHash {
    /// Computes the SHA-256 digest of `data`.
    public static func sha256(_ data: Data) -> Data {
        Data(SHA256.hash(data: data))
    }

    /// Computes the lowercase hexadecimal SHA-256 digest of `data`.
    public static func sha256Hex(_ data: Data) -> String {
        sha256(data).map { String(format: "%02x", $0) }.joined()
    }

    /// Computes the SHA-256 digest of a local file without loading it entirely
    /// into memory.
    ///
    /// - Parameters:
    ///   - fileURL: The local file to hash.
    ///   - bufferSize: The maximum number of bytes read per iteration.
    /// - Returns: The 32-byte SHA-256 digest.
    /// - Throws: `SecureHashError` for invalid arguments, or a Foundation file
    ///   error when the file cannot be opened or read.
    public static func sha256(
        fileAt fileURL: URL,
        bufferSize: Int = 1_048_576
    ) throws -> Data {
        guard fileURL.isFileURL else {
            throw SecureHashError.invalidFileURL
        }
        guard bufferSize > 0 else {
            throw SecureHashError.invalidBufferSize(bufferSize)
        }

        let fileHandle = try FileHandle(forReadingFrom: fileURL)
        defer { try? fileHandle.close() }

        var hasher = SHA256()
        while let data = try fileHandle.read(upToCount: bufferSize),
              !data.isEmpty {
            hasher.update(data: data)
        }
        return Data(hasher.finalize())
    }

    /// Computes the lowercase hexadecimal SHA-256 digest of a local file
    /// without loading it entirely into memory.
    public static func sha256Hex(
        fileAt fileURL: URL,
        bufferSize: Int = 1_048_576
    ) throws -> String {
        try sha256(fileAt: fileURL, bufferSize: bufferSize)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
