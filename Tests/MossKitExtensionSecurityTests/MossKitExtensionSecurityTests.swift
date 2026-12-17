//
//  MossKitExtensionSecurityTests.swift
//  MossKitExtensionSecurityTests
//

import XCTest
import Security
@testable import MossKitExtension

final class MossKitExtensionSecurityTests: XCTestCase {
    func testSecureRandomReturnsRequestedByteCount() throws {
        let data = try SecureRandom.data(count: 32)

        XCTAssertEqual(data.count, 32)
        XCTAssertEqual(try SecureRandom.data(count: 0), Data())
    }

    func testSecureRandomRejectsNegativeByteCount() {
        XCTAssertThrowsError(try SecureRandom.data(count: -1)) { error in
            XCTAssertEqual(
                error as? SecureRandomError,
                .invalidByteCount(-1)
            )
        }
    }

    func testSHA256KnownAnswer() {
        let data = Data("abc".utf8)

        XCTAssertEqual(
            SecureHash.sha256Hex(data),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        )
        XCTAssertEqual(SecureHash.sha256(data).count, 32)
    }

    func testSHA256StreamsFileWithoutChangingDigest() throws {
        let data = Data((0..<8_193).map { UInt8($0 % 251) })
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: fileURL) }
        try data.write(to: fileURL)

        XCTAssertEqual(
            try SecureHash.sha256(fileAt: fileURL, bufferSize: 257),
            SecureHash.sha256(data)
        )
        XCTAssertEqual(
            try SecureHash.sha256Hex(fileAt: fileURL, bufferSize: 511),
            SecureHash.sha256Hex(data)
        )
    }

    func testSHA256StreamsEmptyFile() throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: fileURL) }
        try Data().write(to: fileURL)

        XCTAssertEqual(
            try SecureHash.sha256Hex(fileAt: fileURL),
            SecureHash.sha256Hex(Data())
        )
    }

    func testSHA256FileRejectsInvalidArguments() {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        XCTAssertThrowsError(
            try SecureHash.sha256(fileAt: fileURL, bufferSize: 0)
        ) { error in
            XCTAssertEqual(
                error as? SecureHashError,
                .invalidBufferSize(0)
            )
        }

        XCTAssertThrowsError(
            try SecureHash.sha256(
                fileAt: URL(string: "https://example.com/file")!
            )
        ) { error in
            XCTAssertEqual(error as? SecureHashError, .invalidFileURL)
        }
    }

    func testHMACSHA256RFC4231KnownAnswer() {
        let key = Data(repeating: 0x0b, count: 20)
        let data = Data("Hi There".utf8)

        XCTAssertEqual(
            SecureMAC.hmacSHA256Hex(data, using: key),
            "b0344c61d8db38535ca8afceaf0bf12b"
                + "881dc200c9833da726e9376c2e32cff7"
        )
        XCTAssertEqual(
            SecureMAC.hmacSHA256(data, using: key).count,
            32
        )
    }

    func testHMACSHA256SupportsEmptyKeyAndData() {
        XCTAssertEqual(
            SecureMAC.hmacSHA256Hex(Data(), using: Data()),
            "b613679a0814d9ec772f95d778c35fc5"
                + "ff1697c493715653c6c712144292c5ad"
        )
    }

    func testHKDFSHA256RFC5869KnownAnswer() throws {
        let inputKeyMaterial = Data(repeating: 0x0b, count: 22)
        let salt = Data(0x00...0x0c)
        let info = Data(0xf0...0xf9)

        let output = try SecureKeyDerivation.hkdfSHA256(
            inputKeyMaterial: inputKeyMaterial,
            salt: salt,
            info: info,
            outputByteCount: 42
        )

        XCTAssertEqual(
            output.map { String(format: "%02x", $0) }.joined(),
            "3cb25f25faacd57a90434f64d0362f2a"
                + "2d2d0a90cf1a5a4c5db02d56ecc4c5bf"
                + "34007208d5b887185865"
        )
    }

    func testHKDFSHA256RejectsInvalidOutputLength() {
        for byteCount in [0, 8_161, -1] {
            XCTAssertThrowsError(
                try SecureKeyDerivation.hkdfSHA256(
                    inputKeyMaterial: Data(),
                    outputByteCount: byteCount
                )
            ) { error in
                XCTAssertEqual(
                    error as? SecureKeyDerivationError,
                    .invalidOutputByteCount(byteCount)
                )
            }
        }
    }

    func testAESGCMRoundTripWithAuthenticatedData() throws {
        let key = try SecureRandom.data(count: 32)
        let plaintext = Data("MossKit security".utf8)
        let authenticatedData = Data("context".utf8)

        let sealedData = try AESGCM.seal(
            plaintext,
            using: key,
            authenticating: authenticatedData
        )
        let decrypted = try AESGCM.open(
            sealedData,
            using: key,
            authenticating: authenticatedData
        )

        XCTAssertEqual(decrypted, plaintext)
    }

    func testAESGCMFailsClosedForTamperedData() throws {
        let key = try SecureRandom.data(count: 32)
        var sealedData = try AESGCM.seal(Data("secret".utf8), using: key)
        sealedData[sealedData.index(before: sealedData.endIndex)] ^= 0x01

        XCTAssertThrowsError(try AESGCM.open(sealedData, using: key)) { error in
            XCTAssertEqual(
                error as? AESGCMError,
                .authenticationFailed
            )
        }
    }

    func testAESGCMRejectsInvalidKeyLength() {
        XCTAssertThrowsError(
            try AESGCM.seal(Data(), using: Data(repeating: 0, count: 15))
        ) { error in
            XCTAssertEqual(
                error as? AESGCMError,
                .invalidKeyLength(15)
            )
        }
    }

    func testAESCBCGeneratedIVRoundTrip() throws {
        let key = Data(repeating: 0x2a, count: 32)
        let plaintext = Data("MossKit CBC compatibility".utf8)

        let sealedBox = try AESCBC.seal(plaintext, using: key)
        let decrypted = try AESCBC.open(sealedBox, using: key)

        XCTAssertEqual(
            sealedBox.initializationVector.count,
            AESCBC.initializationVectorSize
        )
        XCTAssertFalse(sealedBox.ciphertext.isEmpty)
        XCTAssertEqual(decrypted, plaintext)
    }

    func testAESCBCExplicitIVIsDeterministic() throws {
        let key = Data((0..<32).map(UInt8.init))
        let initializationVector = Data((0..<16).map(UInt8.init))
        let plaintext = Data("protocol-compatible payload".utf8)

        let first = try AESCBC.encrypt(
            plaintext,
            using: key,
            initializationVector: initializationVector
        )
        let second = try AESCBC.encrypt(
            plaintext,
            using: key,
            initializationVector: initializationVector
        )

        XCTAssertEqual(first, second)
        XCTAssertEqual(
            try AESCBC.decrypt(
                first,
                using: key,
                initializationVector: initializationVector
            ),
            plaintext
        )
    }

    func testAESCBCSupportsEveryAESKeySize() throws {
        let initializationVector = Data(repeating: 0x11, count: 16)
        let plaintext = Data("payload".utf8)

        for keySize in [16, 24, 32] {
            let key = Data(repeating: UInt8(keySize), count: keySize)
            let ciphertext = try AESCBC.encrypt(
                plaintext,
                using: key,
                initializationVector: initializationVector
            )

            XCTAssertEqual(
                try AESCBC.decrypt(
                    ciphertext,
                    using: key,
                    initializationVector: initializationVector
                ),
                plaintext
            )
        }
    }

    func testAESCBCRejectsInvalidInputLengths() {
        let validKey = Data(repeating: 0, count: 32)
        let validIV = Data(repeating: 0, count: 16)

        XCTAssertThrowsError(
            try AESCBC.encrypt(
                Data(),
                using: Data(repeating: 0, count: 15),
                initializationVector: validIV
            )
        ) { error in
            XCTAssertEqual(
                error as? AESCBCError,
                .invalidKeyLength(15)
            )
        }
        XCTAssertThrowsError(
            try AESCBC.encrypt(
                Data(),
                using: validKey,
                initializationVector: Data(repeating: 0, count: 15)
            )
        ) { error in
            XCTAssertEqual(
                error as? AESCBCError,
                .invalidInitializationVectorLength(15)
            )
        }
        XCTAssertThrowsError(
            try AESCBC.decrypt(
                Data(repeating: 0, count: 15),
                using: validKey,
                initializationVector: validIV
            )
        ) { error in
            XCTAssertEqual(
                error as? AESCBCError,
                .invalidCiphertextLength(15)
            )
        }
    }

    func testKeychainDataAndStringLifecycle() throws {
        let store = makeKeychainStore(backend: InMemoryKeychainBackend())
        defer { try? store.removeAll() }

        XCTAssertNil(try store.data(forKey: "data"))
        try store.set(Data([0x01, 0x02]), forKey: "data")
        XCTAssertEqual(try store.data(forKey: "data"), Data([0x01, 0x02]))

        try store.set("first", forKey: "string")
        XCTAssertEqual(try store.string(forKey: "string"), "first")
        try store.set("updated", forKey: "string")
        XCTAssertEqual(try store.string(forKey: "string"), "updated")

        try store.removeValue(forKey: "string")
        XCTAssertNil(try store.string(forKey: "string"))
    }

    func testSystemKeychainWhenTestHostHasEntitlement() throws {
        let store = makeKeychainStore()
        defer { try? store.removeAll() }

        do {
            try store.set("value", forKey: "key")
            XCTAssertEqual(try store.string(forKey: "key"), "value")
        } catch let KeychainStoreError.unhandledStatus(status)
            where status == errSecMissingEntitlement
        {
            throw XCTSkip(
                "The Swift Package test bundle has no Keychain entitlement."
            )
        }
    }

    func testKeychainRejectsInvalidConfiguration() {
        let store = KeychainStore(service: "")

        XCTAssertThrowsError(try store.data(forKey: "key")) { error in
            XCTAssertEqual(error as? KeychainStoreError, .invalidService)
        }
    }

    func testKeychainRetriesAfterConcurrentInsert() throws {
        let backend = InMemoryKeychainBackend(
            simulateDuplicateOnFirstAdd: true
        )
        let store = makeKeychainStore(backend: backend)

        try store.set("value", forKey: "key")

        XCTAssertEqual(try store.string(forKey: "key"), "value")
    }

    private func makeKeychainStore() -> KeychainStore {
        KeychainStore(
            service: "com.mosskit.tests.\(UUID().uuidString)",
            accessibility: .afterFirstUnlockThisDeviceOnly
        )
    }

    private func makeKeychainStore(
        backend: any KeychainBackend
    ) -> KeychainStore {
        KeychainStore(
            service: "com.mosskit.tests.\(UUID().uuidString)",
            accessibility: .afterFirstUnlockThisDeviceOnly,
            backend: backend
        )
    }
}

private final class InMemoryKeychainBackend:
    KeychainBackend,
    @unchecked Sendable
{
    private var storage: [String: Data] = [:]
    private var simulateDuplicateOnFirstAdd: Bool

    init(simulateDuplicateOnFirstAdd: Bool = false) {
        self.simulateDuplicateOnFirstAdd = simulateDuplicateOnFirstAdd
    }

    func copyMatching(_ query: CFDictionary) -> (OSStatus, CFTypeRef?) {
        guard let itemKey = itemKey(from: query),
              let data = storage[itemKey]
        else {
            return (errSecItemNotFound, nil)
        }
        return (errSecSuccess, data as CFData)
    }

    func update(
        _ query: CFDictionary,
        attributes: CFDictionary
    ) -> OSStatus {
        guard let itemKey = itemKey(from: query),
              storage[itemKey] != nil
        else {
            return errSecItemNotFound
        }
        guard let data = valueData(from: attributes) else {
            return errSecParam
        }
        storage[itemKey] = data
        return errSecSuccess
    }

    func add(_ attributes: CFDictionary) -> OSStatus {
        guard let itemKey = itemKey(from: attributes),
              let data = valueData(from: attributes)
        else {
            return errSecParam
        }
        guard storage[itemKey] == nil else {
            return errSecDuplicateItem
        }
        storage[itemKey] = data
        if simulateDuplicateOnFirstAdd {
            simulateDuplicateOnFirstAdd = false
            return errSecDuplicateItem
        }
        return errSecSuccess
    }

    func delete(_ query: CFDictionary) -> OSStatus {
        if let itemKey = itemKey(from: query) {
            return storage.removeValue(forKey: itemKey) == nil
                ? errSecItemNotFound
                : errSecSuccess
        }

        guard let prefix = itemPrefix(from: query) else {
            return errSecParam
        }
        let matchingKeys = storage.keys.filter { $0.hasPrefix(prefix) }
        matchingKeys.forEach { storage.removeValue(forKey: $0) }
        return matchingKeys.isEmpty ? errSecItemNotFound : errSecSuccess
    }

    private func itemKey(from dictionary: CFDictionary) -> String? {
        let dictionary = dictionary as NSDictionary
        guard let prefix = itemPrefix(from: dictionary),
              let account = dictionary[kSecAttrAccount] as? String
        else {
            return nil
        }
        return prefix + account
    }

    private func itemPrefix(from dictionary: CFDictionary) -> String? {
        itemPrefix(from: dictionary as NSDictionary)
    }

    private func itemPrefix(from dictionary: NSDictionary) -> String? {
        guard let service = dictionary[kSecAttrService] as? String else {
            return nil
        }
        let accessGroup = dictionary[kSecAttrAccessGroup] as? String ?? ""
        return "\(accessGroup)|\(service)|"
    }

    private func valueData(from dictionary: CFDictionary) -> Data? {
        (dictionary as NSDictionary)[kSecValueData] as? Data
    }
}
