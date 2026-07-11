import Testing
import Foundation
@testable import AfterthoughtCore

struct DemoSeedServiceTests {
    let service = DemoSeedService()

    @Test func demoProjectNameIsCorrect() {
        #expect(service.demoProjectName == "Supermemory Hackathon Demo")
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
        #expect(maxAge - minAge >= 60)
    }

    @Test func coversForgottennessBuckets() {
        let ages = Set(service.fragments.map(\.daysAgo))
        let zeroToTwo = ages.filter { 0...2 ~= $0 }
        let threeToSeven = ages.filter { 3...7 ~= $0 }
        let eightToTwentyone = ages.filter { 8...21 ~= $0 }
        let twentyTwoToSixty = ages.filter { 22...60 ~= $0 }
        let overSixty = ages.filter { $0 > 60 }

        // Spec defines 5 buckets: 0-2 (0.10), 3-7 (0.30), 8-21 (0.60), 22-60 (0.85), 60+ (1.00)
        #expect(!(zeroToTwo.isEmpty && threeToSeven.isEmpty && eightToTwentyone.isEmpty
                    && twentyTwoToSixty.isEmpty),
                "Need at least one fragment in 0-60 day range")
        #expect(!overSixty.isEmpty,
                "Need at least one fragment older than 60 days for forgottenness=1.0")
    }

    @Test func hasThreeDemoCurrentThoughts() {
        #expect(service.demoCurrentThoughts.count == 3)
    }

    @Test func demoCurrentThoughtsAreNonEmpty() {
        for thought in service.demoCurrentThoughts {
            #expect(!thought.isEmpty)
        }
    }

    @Test func unfinishedFragmentsOutnumberReferences() {
        let unfinishedCount = service.fragments.filter {
            $0.thoughtType == .spark || $0.thoughtType == .question
        }.count
        let referenceCount = service.fragments.filter {
            $0.thoughtType == .reference
        }.count
        // Demo data should favour rough thinking over polished references
        // to meaningfully exercise the Unfinishedness component of Revival Score
        #expect(unfinishedCount >= referenceCount)
    }

    @Test func fragmentHasValidSourceURLWhenSourceTypeIsURL() {
        let urlFragments = service.fragments.filter { $0.sourceType == .url }
        for fragment in urlFragments {
            #expect(fragment.sourceURL != nil)
            #expect(fragment.sourceURL?.starts(with: "https://") == true)
        }
    }
}
