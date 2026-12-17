//
//  MossKitExtensionTests.swift
//  MossKitExtensionTests
//

import XCTest
@testable import MossKitExtension

final class MossKitExtensionTests: XCTestCase {
    func testFoundationAPIsAreAvailable() {
        let value = "4d6f73734b6974"

        XCTAssertEqual(value.decoded(), "MossKit")
        XCTAssertEqual(value.hexDecoded?.hexString, value)
        XCTAssertEqual(
            TimeZone(secondsFromGMT: 19_800)?.utcOffsetString,
            "UTC+05:30"
        )
    }

    func testSecurityAPIsAreAvailable() {
        let data = Data("abc".utf8)
        let expectedHash =
            "ba7816bf8f01cfea414140de5dae2223"
            + "b00361a396177a9cb410ff61f20015ad"

        XCTAssertEqual(
            SecureHash.sha256Hex(data),
            expectedHash
        )
        XCTAssertEqual(data.sha256, SecureHash.sha256(data))
        XCTAssertEqual(data.sha256String, expectedHash)
    }

    func testUniqueTemporaryFileURL() throws {
        let fileManager = FileManager.default
        let directoryName = "mosskit-tests-\(UUID().uuidString)"
        let directoryURL = fileManager.temporaryDirectory
            .appendingPathComponent(directoryName, isDirectory: true)
        defer { try? fileManager.removeItem(at: directoryURL) }

        let fileURL = try fileManager.uniqueTemporaryFileURL(
            inDirectoryNamed: directoryName,
            fileName: "payload",
            pathExtension: "bin"
        )

        XCTAssertTrue(fileManager.fileExists(atPath: directoryURL.path))
        XCTAssertEqual(fileURL.deletingLastPathComponent(), directoryURL)
        XCTAssertTrue(fileURL.lastPathComponent.hasSuffix("_payload.bin"))
        XCTAssertFalse(fileManager.fileExists(atPath: fileURL.path))
    }
}
