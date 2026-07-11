import Foundation

public struct CaptureInput: @unchecked Sendable {
    public let capturedMaterial: String
    public let captureRationale: String
    public let sourceType: SourceType
    public let thoughtType: ThoughtType
    public let sourceTitle: String?
    public let sourceURL: String?
    public let platform: String?
    public let project: Project?

    public init(
        capturedMaterial: String,
        captureRationale: String,
        sourceType: SourceType = .text,
        thoughtType: ThoughtType = .spark,
        sourceTitle: String? = nil,
        sourceURL: String? = nil,
        platform: String? = nil,
        project: Project? = nil
    ) {
        self.capturedMaterial = capturedMaterial
        self.captureRationale = captureRationale
        self.sourceType = sourceType
        self.thoughtType = thoughtType
        self.sourceTitle = sourceTitle
        self.sourceURL = sourceURL
        self.platform = platform
        self.project = project
    }
}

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
        if let title = sourceTitle, !title.isEmpty {
            return title
        }

        if !captureRationale.isEmpty {
            return captureRationale
        }

        let material = capturedMaterial.trimmingCharacters(in: .whitespacesAndNewlines)
        let maxLength = 120
        if material.count > maxLength {
            return String(material.prefix(maxLength)) + "..."
        }
        return material
    }
}

public enum CaptureRationaleValidation: Equatable, Sendable {
    case valid
    case invalid(String)
}
