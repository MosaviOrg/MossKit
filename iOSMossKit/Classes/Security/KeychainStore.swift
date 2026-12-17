//
//  KeychainStore.swift
//  MossKit
//

import Foundation
import Security

protocol KeychainBackend: Sendable {
    func copyMatching(_ query: CFDictionary) -> (OSStatus, CFTypeRef?)
    func update(
        _ query: CFDictionary,
        attributes: CFDictionary
    ) -> OSStatus
    func add(_ attributes: CFDictionary) -> OSStatus
    func delete(_ query: CFDictionary) -> OSStatus
}

private struct SystemKeychainBackend: KeychainBackend {
    func copyMatching(_ query: CFDictionary) -> (OSStatus, CFTypeRef?) {
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query, &result)
        return (status, result)
    }

    func update(
        _ query: CFDictionary,
        attributes: CFDictionary
    ) -> OSStatus {
        SecItemUpdate(query, attributes)
    }

    func add(_ attributes: CFDictionary) -> OSStatus {
        SecItemAdd(attributes, nil)
    }

    func delete(_ query: CFDictionary) -> OSStatus {
        SecItemDelete(query)
    }
}

/// Errors produced by `KeychainStore`.
public enum KeychainStoreError: Error, Equatable, Sendable {
    /// The Keychain service identifier is empty.
    case invalidService
    /// The item key is empty.
    case invalidKey
    /// The configured access group is empty.
    case invalidAccessGroup
    /// Keychain returned an item in an unexpected representation.
    case unexpectedItemData
    /// Security.framework returned an unhandled status.
    case unhandledStatus(OSStatus)
}

/// A generic-password Keychain store for data and UTF-8 strings.
public struct KeychainStore: Sendable {
    /// Supported Keychain accessibility policies.
    public enum Accessibility: Sendable {
        case whenUnlocked
        case whenUnlockedThisDeviceOnly
        case afterFirstUnlock
        case afterFirstUnlockThisDeviceOnly
        case whenPasscodeSetThisDeviceOnly

        fileprivate var securityValue: CFString {
            switch self {
            case .whenUnlocked:
                return kSecAttrAccessibleWhenUnlocked
            case .whenUnlockedThisDeviceOnly:
                return kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            case .afterFirstUnlock:
                return kSecAttrAccessibleAfterFirstUnlock
            case .afterFirstUnlockThisDeviceOnly:
                return kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            case .whenPasscodeSetThisDeviceOnly:
                return kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly
            }
        }
    }

    public let service: String
    public let accessGroup: String?
    public let accessibility: Accessibility
    private let backend: any KeychainBackend

    /// Creates a Keychain store.
    /// - Parameters:
    ///   - service: The service identifier used to isolate stored items.
    ///   - accessGroup: An optional entitled Keychain access group.
    ///   - accessibility: The protection policy applied to stored items.
    public init(
        service: String,
        accessGroup: String? = nil,
        accessibility: Accessibility = .afterFirstUnlockThisDeviceOnly
    ) {
        self.init(
            service: service,
            accessGroup: accessGroup,
            accessibility: accessibility,
            backend: SystemKeychainBackend()
        )
    }

    init(
        service: String,
        accessGroup: String? = nil,
        accessibility: Accessibility = .afterFirstUnlockThisDeviceOnly,
        backend: any KeychainBackend
    ) {
        self.service = service
        self.accessGroup = accessGroup
        self.accessibility = accessibility
        self.backend = backend
    }

    /// Returns the data stored for `key`, or `nil` when no item exists.
    public func data(forKey key: String) throws -> Data? {
        var query = try baseQuery(key: key)
        query[kSecMatchLimit] = kSecMatchLimitOne
        query[kSecReturnData] = true

        let (status, result) = backend.copyMatching(query as CFDictionary)
        switch status {
        case errSecSuccess:
            guard let data = result as? Data else {
                throw KeychainStoreError.unexpectedItemData
            }
            return data
        case errSecItemNotFound:
            return nil
        default:
            throw KeychainStoreError.unhandledStatus(status)
        }
    }

    /// Returns the UTF-8 string stored for `key`, or `nil` when no item exists.
    public func string(forKey key: String) throws -> String? {
        guard let data = try data(forKey: key) else {
            return nil
        }
        guard let value = String(data: data, encoding: .utf8) else {
            throw KeychainStoreError.unexpectedItemData
        }
        return value
    }

    /// Inserts or updates data for `key`.
    public func set(_ data: Data, forKey key: String) throws {
        let query = try baseQuery(key: key)
        let attributes: [CFString: Any] = [
            kSecValueData: data,
            kSecAttrAccessible: accessibility.securityValue
        ]

        let updateStatus = backend.update(
            query as CFDictionary,
            attributes: attributes as CFDictionary
        )
        if updateStatus == errSecSuccess {
            return
        }
        guard updateStatus == errSecItemNotFound else {
            throw KeychainStoreError.unhandledStatus(updateStatus)
        }

        var addQuery = query
        attributes.forEach { addQuery[$0.key] = $0.value }
        let addStatus = backend.add(addQuery as CFDictionary)
        if addStatus == errSecDuplicateItem {
            let retryStatus = backend.update(
                query as CFDictionary,
                attributes: attributes as CFDictionary
            )
            guard retryStatus == errSecSuccess else {
                throw KeychainStoreError.unhandledStatus(retryStatus)
            }
            return
        }
        guard addStatus == errSecSuccess else {
            throw KeychainStoreError.unhandledStatus(addStatus)
        }
    }

    /// Inserts or updates a UTF-8 string for `key`.
    public func set(_ string: String, forKey key: String) throws {
        try set(Data(string.utf8), forKey: key)
    }

    /// Removes the item for `key`. Missing items are treated as success.
    public func removeValue(forKey key: String) throws {
        let status = backend.delete(try baseQuery(key: key) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainStoreError.unhandledStatus(status)
        }
    }

    /// Removes every generic-password item for this service and access group.
    public func removeAll() throws {
        let status = backend.delete(try baseQuery(key: nil) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainStoreError.unhandledStatus(status)
        }
    }

    private func baseQuery(key: String?) throws -> [CFString: Any] {
        guard !service.isEmpty else {
            throw KeychainStoreError.invalidService
        }
        if let key, key.isEmpty {
            throw KeychainStoreError.invalidKey
        }
        if let accessGroup, accessGroup.isEmpty {
            throw KeychainStoreError.invalidAccessGroup
        }

        var query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service
        ]
        if let key {
            query[kSecAttrAccount] = key
        }
        if let accessGroup {
            query[kSecAttrAccessGroup] = accessGroup
        }
        return query
    }
}
