import Foundation
import SwiftData

@Model
public final class Revival {
    public var id: UUID
    public var fragmentId: UUID?
    public var sessionId: UUID?
    public var createdAt: Date

    public var session: RecoverySession?

    public init(
        fragmentId: UUID? = nil,
        sessionId: UUID? = nil,
        recoverySession: RecoverySession? = nil
    ) {
        self.id = UUID()
        self.fragmentId = fragmentId
        self.sessionId = sessionId
        self.createdAt = Date()
        self.session = recoverySession
    }
}
