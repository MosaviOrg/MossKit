//
//  FoundationMigrationTests.swift
//  MossKitTests
//

import Foundation
import MossKit
import XCTest

private final class MigratedAsyncOperation: AsyncOperation, @unchecked Sendable {
    private(set) var didRun = false

    override func main() {
        didRun = true
    }
}

final class FoundationMigrationTests: XCTestCase {
    private enum ProbeError: Error, Equatable {
        case expected
    }

    func testExternalSubclassControlsOperationCompletion() {
        let operation = MigratedAsyncOperation()
        XCTAssertTrue(operation.isAsynchronous)
        XCTAssertTrue(operation.isReady)

        operation.start()
        XCTAssertTrue(operation.didRun)
        XCTAssertTrue(operation.isExecuting)
        XCTAssertFalse(operation.isFinished)

        operation.finish()
        XCTAssertFalse(operation.isExecuting)
        XCTAssertTrue(operation.isFinished)
    }

    func testCancelledOperationDoesNotRunItsWork() {
        let operation = MigratedAsyncOperation()
        operation.cancel()
        operation.start()

        XCTAssertFalse(operation.didRun)
        XCTAssertFalse(operation.isExecuting)
        XCTAssertTrue(operation.isFinished)
    }

    func testMinimumDurationPreservesResultAndWaits() async {
        let duration: TimeInterval = 0.02
        let startedAt = Date()
        let result = await performWithMinimumDuration(duration) {
            42
        }

        XCTAssertEqual(result, 42)
        XCTAssertGreaterThanOrEqual(Date().timeIntervalSince(startedAt), duration)
    }

    func testMinimumDurationPreservesErrorAndWaits() async {
        let duration: TimeInterval = 0.02
        let startedAt = Date()

        do {
            let _: Int = try await performWithMinimumDuration(duration) {
                throw ProbeError.expected
            }
            XCTFail("Expected the original block error")
        } catch {
            XCTAssertEqual(error as? ProbeError, .expected)
            XCTAssertGreaterThanOrEqual(Date().timeIntervalSince(startedAt), duration)
        }
    }

    func testActionRangeUsesUTF16AndPreservesPlaceholdersInValues() throws {
        let action = "张三👩‍💻"
        let result = ActionTextBuilder.build(
            templateText: "%@ invited %@ to %@",
            actionText: action,
            prefixText: ["😀%@"],
            suffixText: ["项目%@"]
        )

        XCTAssertEqual(result.text, "😀%@ invited 张三👩‍💻 to 项目%@")
        let range = try XCTUnwrap(result.actionRange)
        XCTAssertEqual(range, (result.text as NSString).range(of: action))
        XCTAssertEqual((result.text as NSString).substring(with: range), action)
    }

    func testActionTextResultCanBeCreatedOutsideTheModule() {
        let result = ActionTextBuilder.TextWithRange(text: "", actionRange: nil)

        XCTAssertEqual(result.text, "")
        XCTAssertNil(result.actionRange)
    }
}
