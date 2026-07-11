import Foundation
import SwiftData

@Model
public final class Project {
    public var id: UUID
    public var name: String
    public var projectDescription: String?
    public var createdAt: Date
    public var isDemo: Bool

    @Relationship(deleteRule: .cascade, inverse: \IdeaFragment.project)
    public var fragments: [IdeaFragment]

    @Relationship(deleteRule: .cascade, inverse: \RecoverySession.project)
    public var sessions: [RecoverySession]

    public init(
        name: String,
        description: String? = nil,
        isDemo: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.projectDescription = description
        self.createdAt = Date()
        self.isDemo = isDemo
        self.fragments = []
        self.sessions = []
    }
}
