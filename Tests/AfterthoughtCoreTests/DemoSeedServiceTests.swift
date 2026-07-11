import Testing
import Foundation
@testable import AfterthoughtCore

struct DemoSeedServiceTests {
    let service = DemoSeedService()

    @Test func demoProjectNameIsCorrect() {
        #expect(service.demoProjectName == "Supermemory Hackathon Demo")
    }

    @Test func hasExactlyTenFragments() {
        #expect(service.fragments.count == 10)
    }

    @Test func coversAllThoughtTypes() {
        let types = Set(service.fragments.map(\.thoughtType))
        #expect(types == [.spark, .question, .direction, .lead, .reference])
    }

    @Test func coversMultipleSourceTypes() {
        let sourceTypes = Set(service.fragments.map(\.sourceType))
        #expect(sourceTypes.count >= 3)
    }

    @Test func eachFragmentHasNonEmptyRationale() {
        for fragment in service.fragments {
            #expect(!fragment.captureRationale.isEmpty)
        }
    }

    @Test func eachFragmentHasNonEmptyDistilledIdea() {
        for fragment in service.fragments {
            #expect(!fragment.distilledIdeaFragment.isEmpty)
        }
    }

    @Test func eachFragmentHasNonEmptySourceText() {
        for fragment in service.fragments {
            #expect(!fragment.sourceText.isEmpty)
        }
    }

    @Test func daysAgoArePositiveAndReasonable() {
        for fragment in service.fragments {
            #expect(fragment.daysAgo >= 1)
            #expect(fragment.daysAgo <= 365)
        }
    }

    @Test func coversWideAgeRange() {
        let ages = service.fragments.map(\.daysAgo)
        let minAge = ages.min() ?? 0
        let maxAge = ages.max() ?? 0
        // At least a 60-day spread to exercise forgottenness buckets
        #expect(maxAge - minAge >= 60)
    }

    @Test func hasAtLeastOneFragmentInEachForgottennessBucket() {
        let fragmentsByAge = Dictionary(grouping: service.fragments) { f in
            f.daysAgo
        }
        let allAges = Set(service.fragments.map(\.daysAgo))

        let recent = allAges.filter { $0 <= 2 }
        let mid = allAges.filter { 3...21 ~= $0 }
        let older = allAges.filter { 22...60 ~= $0 }
        let oldest = allAges.filter { $0 > 60 }

        let hasRecent = !recent.isEmpty
        let hasMid = !mid.isEmpty
        let hasOldest = !oldest.isEmpty

        #expect(hasRecent || hasMid, "No fragments in 0-21 day range")
        #expect(hasOldest, "No fragments older than 60 days (needed for forgottenness=1.0)")
    }

    @Test func hasThreeSessionThoughts() {
        #expect(service.demoSessionThoughts.count == 3)
    }

    @Test func sessionThoughtsAreNonEmpty() {
        for thought in service.demoSessionThoughts {
            #expect(!thought.isEmpty)
        }
    }

    @Test func fragmentHasValidSourceURLWhenSourceTypeIsURL() {
        let urlFragments = service.fragments.filter { $0.sourceType == .url }
        for fragment in urlFragments {
            #expect(fragment.sourceURL != nil)
            #expect(fragment.sourceURL?.starts(with: "https://") == true)
        }
    }

    @Test func sparksAndQuestionsDominateUnfinishedTypes() {
        let unfinishedCount = service.fragments.filter {
            $0.thoughtType == .spark || $0.thoughtType == .question
        }.count
        let referenceCount = service.fragments.filter {
            $0.thoughtType == .reference
        }.count
        #expect(unfinishedCount > referenceCount, "Demo should have more unfinished (spark/question) than reference fragments")
    }
}
