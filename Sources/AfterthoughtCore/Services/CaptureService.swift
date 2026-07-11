import Foundation

public final class CaptureService: Sendable {
    private let genericRationales: Set<String> = [
        "interesting", "cool", "save", "later", "nice", "good", "neat",
        "wow", "great", "awesome", "amazing", "useful", "important",
        "remember", "check", "read", "watch", "todo",
    ]

    public init() {}

    public func validateRationale(_ rationale: String) -> CaptureRationaleValidation {
        let trimmed = rationale.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmed.count >= 12 else {
            return .invalid("Make your rationale a bit more specific — aim for at least 12 characters so Future Me knows why this mattered.")
        }

        let lowercased = trimmed.lowercased()
        if genericRationales.contains(lowercased) {
            return .invalid("\"\(trimmed)\" alone won't help Future Me remember why you saved this. Tell me what stood out.")
        }

        return .valid
    }

    public func autoFillDistilledFragment(
        capturedMaterial: String,
        captureRationale: String,
        sourceTitle: String?
    ) -> String {
        if !captureRationale.isEmpty {
            return captureRationale
        }

        if !capturedMaterial.isEmpty {
            let material = capturedMaterial.trimmingCharacters(in: .whitespacesAndNewlines)
            let maxLength = 120
            if material.count > maxLength {
                return String(material.prefix(maxLength)) + "..."
            }
            return material
        }

        if let title = sourceTitle, !title.isEmpty {
            return title
        }

        return ""
    }
}

public enum CaptureRationaleValidation: Equatable, Sendable {
    case valid
    case invalid(String)
}
