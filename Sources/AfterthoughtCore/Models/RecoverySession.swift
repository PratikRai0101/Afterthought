import Foundation
import SwiftData

@Model
public final class RecoverySession {
    public var id: UUID
    public var currentThought: String
    public var createdAt: Date
    public var supermemoryId: String?
    public var syncState: String

    public var project: Project?

    @Relationship(deleteRule: .cascade)
    public var revivals: [Revival]

    public init(
        currentThought: String,
        project: Project? = nil
    ) {
        self.id = UUID()
        self.currentThought = currentThought
        self.createdAt = Date()
        self.supermemoryId = nil
        self.syncState = SyncState.pendingSync.rawValue
        self.project = project
        self.revivals = []
    }
}
