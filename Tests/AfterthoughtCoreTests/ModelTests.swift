import Testing
import Foundation
@testable import AfterthoughtCore

struct ProjectModelTests {
    @Test func createsWithGivenName() {
        let project = Project(name: "Test Project")
        #expect(project.name == "Test Project")
    }

    @Test func createsWithOptionalDescription() {
        let project = Project(name: "Test", description: "A description")
        #expect(project.projectDescription == "A description")
    }

    @Test func createsWithNilDescriptionByDefault() {
        let project = Project(name: "Test")
        #expect(project.projectDescription == nil)
    }

    @Test func generatesUUIDOnInit() {
        let project = Project(name: "Test")
        #expect(!project.id.uuidString.isEmpty)
    }

    @Test func uniqueUUIDsPerInstance() {
        let p1 = Project(name: "A")
        let p2 = Project(name: "B")
        #expect(p1.id != p2.id)
    }

    @Test func isNotDemoByDefault() {
        let project = Project(name: "Test")
        #expect(project.isDemo == false)
    }

    @Test func isDemoWhenFlagged() {
        let project = Project(name: "Demo", isDemo: true)
        #expect(project.isDemo == true)
    }

    @Test func startsWithEmptyFragments() {
        let project = Project(name: "Test")
        #expect(project.fragments.isEmpty)
    }

    @Test func startsWithEmptySessions() {
        let project = Project(name: "Test")
        #expect(project.sessions.isEmpty)
    }
}

struct IdeaFragmentModelTests {
    @Test func createsWithRequiredFields() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test idea",
            captureRationale: "Because it matters"
        )
        #expect(fragment.distilledIdeaFragment == "Test idea")
        #expect(fragment.captureRationale == "Because it matters")
    }

    @Test func defaultsToAvailableStatus() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because it matters"
        )
        #expect(fragment.status == FragmentStatus.available.rawValue)
    }

    @Test func defaultsToPendingSync() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because it matters"
        )
        #expect(fragment.syncState == SyncState.pendingSync.rawValue)
    }

    @Test func defaultsToSparkThoughtType() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because it matters"
        )
        #expect(fragment.thoughtType == ThoughtType.spark.rawValue)
    }

    @Test func defaultsToTextSourceType() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because it matters"
        )
        #expect(fragment.sourceType == SourceType.text.rawValue)
    }

    @Test func mapsThoughtTypeEnumToString() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Question",
            captureRationale: "Because I wonder",
            thoughtType: .question
        )
        #expect(fragment.thoughtType == "Question")
    }

    @Test func mapsSourceTypeEnumToString() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "URL",
            captureRationale: "Because link",
            sourceType: .url
        )
        #expect(fragment.sourceType == "url")
    }

    @Test func generatesUUID() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because"
        )
        #expect(!fragment.id.uuidString.isEmpty)
    }

    @Test func uniqueUUIDsAcrossFragments() {
        let f1 = IdeaFragment(distilledIdeaFragment: "A", captureRationale: "Because")
        let f2 = IdeaFragment(distilledIdeaFragment: "B", captureRationale: "Because")
        #expect(f1.id != f2.id)
    }

    @Test func hasNoSupermemoryIdByDefault() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because"
        )
        #expect(fragment.supermemoryId == nil)
    }

    @Test func revivalCountStartsAtZero() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because"
        )
        #expect(fragment.revivalCount == 0)
    }

    @Test func notDemoByDefault() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Test",
            captureRationale: "Because"
        )
        #expect(fragment.isDemo == false)
    }

    @Test func isDemoWhenFlagged() {
        let fragment = IdeaFragment(
            distilledIdeaFragment: "Demo",
            captureRationale: "Because",
            isDemo: true
        )
        #expect(fragment.isDemo == true)
    }
}

struct RecoverySessionModelTests {
    @Test func createsWithCurrentThought() {
        let session = RecoverySession(currentThought: "What should I build?")
        #expect(session.currentThought == "What should I build?")
    }

    @Test func defaultsToPendingSync() {
        let session = RecoverySession(currentThought: "Test")
        #expect(session.syncState == SyncState.pendingSync.rawValue)
    }

    @Test func hasNoSupermemoryIdByDefault() {
        let session = RecoverySession(currentThought: "Test")
        #expect(session.supermemoryId == nil)
    }

    @Test func startsWithEmptyRevivals() {
        let session = RecoverySession(currentThought: "Test")
        #expect(session.revivals.isEmpty)
    }

    @Test func generatesUUID() {
        let session = RecoverySession(currentThought: "Test")
        #expect(!session.id.uuidString.isEmpty)
    }
}

struct RevivalModelTests {
    @Test func createsWithFragmentId() {
        let fragmentId = UUID()
        let revival = Revival(fragmentId: fragmentId)
        #expect(revival.fragmentId == fragmentId)
    }

    @Test func createsWithSessionId() {
        let sessionId = UUID()
        let revival = Revival(sessionId: sessionId)
        #expect(revival.sessionId == sessionId)
    }

    @Test func createsWithBothIds() {
        let fragmentId = UUID()
        let sessionId = UUID()
        let revival = Revival(fragmentId: fragmentId, sessionId: sessionId)
        #expect(revival.fragmentId == fragmentId)
        #expect(revival.sessionId == sessionId)
    }

    @Test func generatesUUID() {
        let revival = Revival()
        #expect(!revival.id.uuidString.isEmpty)
    }

    @Test func hasNilIdsByDefault() {
        let revival = Revival()
        #expect(revival.fragmentId == nil)
        #expect(revival.sessionId == nil)
    }
}

struct SearchResultModelTests {
    @Test func effectiveContentReturnsContentFirst() {
        let result = SearchResult(
            id: "1",
            content: "main content",
            memory: "memory content",
            score: nil,
            metadata: nil
        )
        #expect(result.effectiveContent == "main content")
    }

    @Test func effectiveContentFallsBackToMemory() {
        let result = SearchResult(
            id: "1",
            content: nil,
            memory: "memory fallback",
            score: nil,
            metadata: nil
        )
        #expect(result.effectiveContent == "memory fallback")
    }

    @Test func effectiveContentReturnsEmptyWhenBothNil() {
        let result = SearchResult(
            id: "1",
            content: nil,
            memory: nil,
            score: nil,
            metadata: nil
        )
        #expect(result.effectiveContent.isEmpty)
    }

    @Test func effectiveContentPrefersContentOverMemory() {
        let result = SearchResult(
            id: "1",
            content: "explicit content",
            memory: "memory content that should not appear",
            score: nil,
            metadata: nil
        )
        #expect(result.effectiveContent == "explicit content")
        #expect(result.effectiveContent != "memory content that should not appear")
    }
}
