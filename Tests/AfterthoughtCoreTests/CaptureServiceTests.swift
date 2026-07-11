import Testing
import Foundation
@testable import AfterthoughtCore

struct CaptureServiceTests {
    let service = CaptureService()

    @Test func validatesMinimumLength() {
        let result = service.validateRationale("Hi")
        guard case let .invalid(message) = result else {
            Issue.record("Expected invalid for short rationale")
            return
        }
        #expect(message.contains("12 characters"))
    }

    @Test func rejectsEmptyRationale() {
        let result = service.validateRationale("   ")
        guard case .invalid = result else {
            Issue.record("Expected invalid for whitespace-only rationale")
            return
        }
    }

    @Test func rejectsGenericRationales() {
        for generic in ["interesting", "cool", "save", "later", "nice"] {
            let result = service.validateRationale(generic)
            guard case .invalid = result else {
                Issue.record("Expected invalid for generic rationale: \(generic)")
                return
            }
        }
    }

    @Test func acceptsValidRationale() {
        let result = service.validateRationale("This approach solves the offline-first sync problem elegantly")
        #expect(result == .valid)
    }

    @Test func acceptsRationaleAtExactBoundary() {
        let result = service.validateRationale("12 chars ok!")
        #expect(result == .valid)
    }

    @Test func autoFillUsesSourceTitleWhenAvailable() {
        let result = service.autoFillDistilledFragment(
            capturedMaterial: "some long text here",
            captureRationale: "my rationale",
            sourceTitle: "My Article Title"
        )
        #expect(result == "My Article Title")
    }

    @Test func autoFillUsesRationaleWhenNoTitle() {
        let result = service.autoFillDistilledFragment(
            capturedMaterial: "some long text here",
            captureRationale: "my rationale",
            sourceTitle: nil
        )
        #expect(result == "my rationale")
    }

    @Test func autoFillTruncatesLongMaterial() {
        let material = String(repeating: "a", count: 200)
        let result = service.autoFillDistilledFragment(
            capturedMaterial: material,
            captureRationale: "",
            sourceTitle: nil
        )
        #expect(result.hasSuffix("..."))
        #expect(result.count == 123)
    }

    @Test func autoFillUsesMaterialWhenBothTitleAndRationaleEmpty() {
        let result = service.autoFillDistilledFragment(
            capturedMaterial: "just some material",
            captureRationale: "",
            sourceTitle: nil
        )
        #expect(result == "just some material")
    }
}
