public enum SourceType: String, Codable, CaseIterable, Sendable {
    case text
    case screenshot
    case url
    case snippet
    case article
    case social
    case video
}
