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
        let threeToSeven = ages.filter { 3...7 ~= $0 }
        let eightToTwentyone = ages.filter { 8...21 ~= $0 }
        let overSixty = ages.filter { $0 > 60 }

        #expect(!(threeToSeven.isEmpty && eightToTwentyone.isEmpty),
                "Need at least one fragment in 3-7 or 8-21 day range")
        #expect(!overSixty.isEmpty,
                "Need at least one fragment older than 60 days for forgottenness=1.0")
    }

    @Test func hasThreeDemoCurrentThoughts() {
        #expect(service.demoCurrentThoughts.count == 3)
    }

    @Test func demoThoughtsAreNonEmpty() {
        for thought in service.demoCurrentThoughts {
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
}
