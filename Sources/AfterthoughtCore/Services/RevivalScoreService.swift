import Foundation

public struct RevivalScoreInput: Sendable {
    public let semanticMatch: Double
    public let thoughtType: ThoughtType
    public let projectRelevanceScope: ProjectRelevanceScope
    public let daysSinceLastRevivalOrCreation: Int
    public let revivalFeedback: RevivalFeedbackType

    public init(
        semanticMatch: Double,
        thoughtType: ThoughtType,
        projectRelevanceScope: ProjectRelevanceScope,
        daysSinceLastRevivalOrCreation: Int,
        revivalFeedback: RevivalFeedbackType
    ) {
        self.semanticMatch = semanticMatch
        self.thoughtType = thoughtType
        self.projectRelevanceScope = projectRelevanceScope
        self.daysSinceLastRevivalOrCreation = daysSinceLastRevivalOrCreation
        self.revivalFeedback = revivalFeedback
    }
}

public enum ProjectRelevanceScope: String, Sendable {
    case sameProject = "Same Project"
    case previousSessionSameProject = "Previous Session Same Project"
    case sameTopicOverlap = "Same Topic Overlap"
    case inbox = "Inbox"
    case differentProject = "Different Project"
}

public enum RevivalFeedbackType: String, Sendable {
    case revivedSameProject = "Previously Revived in Same Project"
    case revivedElsewhere = "Previously Revived Elsewhere"
    case noFeedback = "No Prior Feedback"
    case notNowSameProject = "Not Now in Same Project"
    case notNowCurrentSession = "Not Now in Current Session"
}

public final class RevivalScoreService: Sendable {
    public init() {}

    public func computeScore(from input: RevivalScoreInput) -> Double {
        let semanticComponent = 0.50 * input.semanticMatch
        let unfinishednessComponent = 0.20 * unfinishednessValue(for: input.thoughtType)
        let projectComponent = 0.15 * projectRelevanceValue(for: input.projectRelevanceScope)
        let forgottennessComponent = 0.10 * forgottennessValue(days: input.daysSinceLastRevivalOrCreation)
        let feedbackComponent = 0.05 * revivalFeedbackValue(for: input.revivalFeedback)

        return semanticComponent + unfinishednessComponent + projectComponent + forgottennessComponent + feedbackComponent
    }

    public func confidenceLabel(for score: Double) -> ConfidenceLabel {
        switch score {
        case 0.7...: return .strong
        case 0.45..<0.7: return .possible
        default: return .faint
        }
    }

    public func unfinishednessValue(for type: ThoughtType) -> Double {
        switch type {
        case .spark: return 1.00
        case .question: return 0.95
        case .direction: return 0.80
        case .lead: return 0.65
        case .reference: return 0.30
        }
    }

    public func projectRelevanceValue(for scope: ProjectRelevanceScope) -> Double {
        switch scope {
        case .sameProject: return 1.00
        case .previousSessionSameProject: return 0.90
        case .sameTopicOverlap: return 0.70
        case .inbox: return 0.50
        case .differentProject: return 0.35
        }
    }

    public func forgottennessValue(days: Int) -> Double {
        switch days {
        case 0...2: return 0.10
        case 3...7: return 0.30
        case 8...21: return 0.60
        case 22...60: return 0.85
        default: return 1.00
        }
    }

    public func revivalFeedbackValue(for feedback: RevivalFeedbackType) -> Double {
        switch feedback {
        case .revivedSameProject: return 1.00
        case .revivedElsewhere: return 0.70
        case .noFeedback: return 0.50
        case .notNowSameProject: return 0.15
        case .notNowCurrentSession: return 0.00
        }
    }

    public func generateExplanation(
        score: Double,
        thoughtType: ThoughtType,
        captureRationale: String,
        projectRelevanceScope: ProjectRelevanceScope,
        sharedTopics: [String]
    ) -> String {
        let sharedTopicPhrase = sharedTopics.first ?? "similar ideas"
        var explanation: String

        switch projectRelevanceScope {
        case .sameProject:
            explanation = "This came from the same project and shares the theme \"\(sharedTopicPhrase).\""
        case .differentProject:
            explanation = "This came from another project, but shares the theme \"\(sharedTopicPhrase).\""
        default:
            explanation = "This may matter now because your current thought and this fragment both point toward \"\(sharedTopicPhrase).\""
        }

        explanation += "\nYou originally saved it because: \"\(captureRationale)\""

        return explanation
    }
}
