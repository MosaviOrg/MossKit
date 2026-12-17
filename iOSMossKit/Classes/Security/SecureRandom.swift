//
//  SecureRandom.swift
//  MossKit
//

import Foundation
import Security

/// Errors produced while generating cryptographically secure random data.
public enum SecureRandomError: Error, Equatable, Sendable {
    /// The requested byte count was negative.
    case invalidByteCount(Int)
    /// Security.framework could not generate random data.
    case generationFailed(status: OSStatus)
}

/// Cryptographically secure random data backed by `SecRandomCopyBytes`.
public enum SecureRandom {
    /// Generates the requested number of random bytes.
    /// - Parameter count: The number of bytes to generate.
    /// - Returns: Random data with exactly `count` bytes.
    /// - Throws: `SecureRandomError` for an invalid count or system failure.
    public static func data(count: Int) throws -> Data {
        guard count >= 0 else {
            throw SecureRandomError.invalidByteCount(count)
        }
        guard count > 0 else {
            return Data()
        }

        var data = Data(count: count)
        let status = data.withUnsafeMutableBytes { buffer -> OSStatus in
            guard let baseAddress = buffer.baseAddress else {
                return errSecAllocate
            }
            return SecRandomCopyBytes(kSecRandomDefault, count, baseAddress)
        }

        guard status == errSecSuccess else {
            throw SecureRandomError.generationFailed(status: status)
        }
        return data
    }
}
