//
//  MossKitTests.swift
//  MossKitTests
//

import XCTest
import UIKit
@testable import MossKit

final class MossKitTests: XCTestCase {
    func testHexEncodingRoundTrip() {
        let value = "4d6f73734b6974"

        XCTAssertEqual(value.decoded(), "MossKit")
        XCTAssertEqual(value.hexDecoded?.hexString, value)
    }

    func testHexDecodingAcceptsBothCasesAndRejectsInvalidInput() {
        XCTAssertEqual("8F31".hexDecoded, Data([0x8F, 0x31]))
        XCTAssertEqual("8f31".hexDecoded, Data([0x8F, 0x31]))
        XCTAssertEqual("".hexDecoded, Data())
        XCTAssertNil("abc".hexDecoded)
        XCTAssertNil("0g".hexDecoded)
        XCTAssertNil("+F".hexDecoded)

        let bytes = Data((0...255).map { UInt8($0) })
        XCTAssertEqual(bytes.hexString.hexDecoded, bytes)
    }

    func testObjectiveCAPIsAreExported() {
        XCTAssertNotNil(KeyValueCache.self)
        XCTAssertTrue(NSObject.responds(to: #selector(NSObject.swizzleInstanceMethod(_:with:))))
    }

    func testKeyboardAvoidanceCompatibility() {
        let containerView = UIView()
        let textField = UITextField()
        containerView.addSubview(textField)

        XCTAssertTrue(textField.kbMoving.enable)
        XCTAssertEqual(textField.kbMoving.offset, 50)
        XCTAssertTrue(textField.kbMoving.kbMovingView === containerView)

        let customMovingView = UIView()
        textField.kbMoving.kbMovingView = customMovingView
        XCTAssertTrue(textField.kbMoving.kbMovingView === customMovingView)

        textField.kbMoving.kbMovingView = nil
        XCTAssertNil(textField.kbMoving.kbMovingView)

        textField.removeFromSuperview()
        containerView.addSubview(textField)
        XCTAssertTrue(textField.kbMoving.kbMovingView === containerView)

        let searchBar = UISearchBar()
        containerView.addSubview(searchBar)
        XCTAssertNil(searchBar.searchTextField.kbMoving.kbMovingView)

        MSKeyboardAvoidance.appearance().offset = 64
        XCTAssertEqual(UITextField().kbMoving.offset, 64)
        MSKeyboardAvoidance.appearance().offset = 50
    }

    func testSecurityAPIsAreReexported() {
        XCTAssertEqual(try SecureRandom.data(count: 16).count, 16)
    }

    func testApplicationVersionComparison() {
        XCTAssertTrue(UIApplication.isCurrentVersion(atLeast: nil))
        XCTAssertTrue(UIApplication.isCurrentVersion(atLeast: ""))
        XCTAssertTrue(UIApplication.isCurrentVersion(atLeast: "0.0.0"))
        XCTAssertFalse(UIApplication.isCurrentVersion(atLeast: "999999.0.0"))
    }
}
