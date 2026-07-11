import Foundation
import SwiftData

@Model
public final class IdeaFragment {
    public var id: UUID
    public var distilledIdeaFragment: String
    public var captureRationale: String
    public var sourceText: String?
    public var sourceTitle: String?
    public var sourceURL: String?
    public var screenshotPath: String?
    public var platform: String?
    public var thoughtType: String
    public var sourceType: String
    public var status: String
    public var syncState: String
    public var supermemoryId: String?
    public var createdAt: Date
    public var updatedAt: Date
    public var lastRevivedAt: Date?
    public var revivalCount: Int
    public var isDemo: Bool

    public var project: Project?

    public init(
        distilledIdeaFragment: String,
        captureRationale: String,
        sourceText: String? = nil,
        sourceTitle: String? = nil,
        sourceURL: String? = nil,
        screenshotPath: String? = nil,
        platform: String? = nil,
        thoughtType: ThoughtType = .spark,
        sourceType: SourceType = .text,
        project: Project? = nil,
        isDemo: Bool = false
    ) {
        self.id = UUID()
        self.distilledIdeaFragment = distilledIdeaFragment
        self.captureRationale = captureRationale
        self.sourceText = sourceText
        self.sourceTitle = sourceTitle
        self.sourceURL = sourceURL
        self.screenshotPath = screenshotPath
        self.platform = platform
        self.thoughtType = thoughtType.rawValue
        self.sourceType = sourceType.rawValue
        self.status = FragmentStatus.available.rawValue
        self.syncState = SyncState.pendingSync.rawValue
        self.supermemoryId = nil
        self.createdAt = Date()
        self.updatedAt = Date()
        self.lastRevivedAt = nil
        self.revivalCount = 0
        self.isDemo = isDemo
        self.project = project
    }
}
