import Testing
import Foundation
@testable import AfterthoughtCore

struct RevivalScoreServiceTests {
    let service = RevivalScoreService()

    // MARK: - Unfinishedness

    @Test func unfinishednessSpark() {
        #expect(service.unfinishednessValue(for: .spark) == 1.00)
    }

    @Test func unfinishednessQuestion() {
        #expect(service.unfinishednessValue(for: .question) == 0.95)
    }

    @Test func unfinishednessDirection() {
        #expect(service.unfinishednessValue(for: .direction) == 0.80)
    }

    @Test func unfinishednessLead() {
        #expect(service.unfinishednessValue(for: .lead) == 0.65)
    }

    @Test func unfinishednessReference() {
        #expect(service.unfinishednessValue(for: .reference) == 0.30)
    }

    // MARK: - Project Relevance

    @Test func projectRelevanceSameProject() {
        #expect(service.projectRelevanceValue(for: .sameProject) == 1.00)
    }

    @Test func projectRelevancePreviousSession() {
        #expect(service.projectRelevanceValue(for: .previousSessionSameProject) == 0.90)
    }

    @Test func projectRelevanceTopicOverlap() {
        #expect(service.projectRelevanceValue(for: .sameTopicOverlap) == 0.70)
    }

    @Test func projectRelevanceInbox() {
        #expect(service.projectRelevanceValue(for: .inbox) == 0.50)
    }

    @Test func projectRelevanceDifferentProject() {
        #expect(service.projectRelevanceValue(for: .differentProject) == 0.35)
    }

    // MARK: - Forgottenness

    @Test(arguments: [
        (0, 0.10), (1, 0.10), (2, 0.10),
        (3, 0.30), (5, 0.30), (7, 0.30),
        (8, 0.60), (14, 0.60), (21, 0.60),
        (22, 0.85), (40, 0.85), (60, 0.85),
        (61, 1.00), (100, 1.00),
    ])
    func forgottennessBuckets(days: Int, expected: Double) {
        #expect(service.forgottennessValue(days: days) == expected)
    }

    // MARK: - Revival Feedback

    @Test func feedbackRevivedSameProject() {
        #expect(service.revivalFeedbackValue(for: .revivedSameProject) == 1.00)
    }

    @Test func feedbackRevivedElsewhere() {
        #expect(service.revivalFeedbackValue(for: .revivedElsewhere) == 0.70)
    }

    @Test func feedbackNoPrior() {
        #expect(service.revivalFeedbackValue(for: .noFeedback) == 0.50)
    }

    @Test func feedbackNotNowSameProject() {
        #expect(service.revivalFeedbackValue(for: .notNowSameProject) == 0.15)
    }

    @Test func feedbackNotNowCurrentSession() {
        #expect(service.revivalFeedbackValue(for: .notNowCurrentSession) == 0.00)
    }

    // MARK: - Confidence Labels

    @Test func confidenceLabelStrong() {
        #expect(service.confidenceLabel(for: 0.90) == .strong)
        #expect(service.confidenceLabel(for: 0.70) == .strong)
    }

    @Test func confidenceLabelPossible() {
        #expect(service.confidenceLabel(for: 0.69) == .possible)
        #expect(service.confidenceLabel(for: 0.45) == .possible)
    }

    @Test func confidenceLabelFaint() {
        #expect(service.confidenceLabel(for: 0.44) == .faint)
        #expect(service.confidenceLabel(for: 0.0) == .faint)
    }

    // MARK: - Full Score Computation

    @Test func perfectScore() {
        let input = RevivalScoreInput(
            semanticMatch: 1.0,
            thoughtType: .spark,
            projectRelevanceScope: .sameProject,
            daysSinceLastRevivalOrCreation: 61,
            revivalFeedback: .revivedSameProject
        )
        let score = service.computeScore(from: input)
        #expect(score == 1.0)
    }

    @Test func lowEndScore() {
        let input = RevivalScoreInput(
            semanticMatch: 0.0,
            thoughtType: .reference,
            projectRelevanceScope: .differentProject,
            daysSinceLastRevivalOrCreation: 0,
            revivalFeedback: .notNowCurrentSession
        )
        let score = service.computeScore(from: input)
        // Minimum achievable score: reference(0.30)*0.20 + diffProject(0.35)*0.15 + forgotten(0.10)*0.10 = 0.1225
        #expect(abs(score - 0.1225) < 0.001)
    }

    @Test func typicalScore() {
        let input = RevivalScoreInput(
            semanticMatch: 0.7,
            thoughtType: .question,
            projectRelevanceScope: .sameProject,
            daysSinceLastRevivalOrCreation: 14,
            revivalFeedback: .noFeedback
        )
        let score = service.computeScore(from: input)
        // 0.50*0.70 + 0.20*0.95 + 0.15*1.00 + 0.10*0.60 + 0.05*0.50
        // = 0.350 + 0.190 + 0.150 + 0.060 + 0.025 = 0.775
        #expect(abs(score - 0.775) < 0.001)
    }

    // MARK: - Score Ordering

    @Test func sparkOutranksReference() {
        let spark = service.computeScore(from: RevivalScoreInput(
            semanticMatch: 0.5, thoughtType: .spark,
            projectRelevanceScope: .sameProject, daysSinceLastRevivalOrCreation: 30,
            revivalFeedback: .noFeedback
        ))
        let reference = service.computeScore(from: RevivalScoreInput(
            semanticMatch: 0.5, thoughtType: .reference,
            projectRelevanceScope: .sameProject, daysSinceLastRevivalOrCreation: 30,
            revivalFeedback: .noFeedback
        ))
        #expect(spark > reference)
    }

    @Test func forgottenFragmentOutranksRecent() {
        let old = service.computeScore(from: RevivalScoreInput(
            semanticMatch: 0.5, thoughtType: .spark,
            projectRelevanceScope: .sameProject, daysSinceLastRevivalOrCreation: 61,
            revivalFeedback: .noFeedback
        ))
        let recent = service.computeScore(from: RevivalScoreInput(
            semanticMatch: 0.5, thoughtType: .spark,
            projectRelevanceScope: .sameProject, daysSinceLastRevivalOrCreation: 1,
            revivalFeedback: .noFeedback
        ))
        #expect(old > recent)
    }

    // MARK: - Explanation Generation

    @Test func explanationSameProject() {
        let explanation = service.generateExplanation(
            score: 0.7,
            thoughtType: .spark,
            captureRationale: "This is a promising approach",
            projectRelevanceScope: .sameProject,
            sharedTopics: ["local-first memory"]
        )
        #expect(explanation.contains("same project"))
        #expect(explanation.contains("local-first memory"))
        #expect(explanation.contains("This is a promising approach"))
    }

    @Test func explanationDifferentProject() {
        let explanation = service.generateExplanation(
            score: 0.5,
            thoughtType: .question,
            captureRationale: "Need to research this more",
            projectRelevanceScope: .differentProject,
            sharedTopics: ["sync strategies"]
        )
        #expect(explanation.contains("another project"))
        #expect(explanation.contains("sync strategies"))
    }

    @Test func explanationDefaultScope() {
        let explanation = service.generateExplanation(
            score: 0.3,
            thoughtType: .reference,
            captureRationale: "Good reference material",
            projectRelevanceScope: .inbox,
            sharedTopics: ["architecture"]
        )
        #expect(explanation.contains("may matter now"))
        #expect(explanation.contains("architecture"))
    }
}
