import Foundation

public final class DemoSeedService: Sendable {
    public init() {}

    public struct SeedFragment: Sendable {
        public let distilledIdeaFragment: String
        public let captureRationale: String
        public let sourceText: String
        public let sourceTitle: String?
        public let sourceURL: String?
        public let thoughtType: ThoughtType
        public let sourceType: SourceType
        public let daysAgo: Int

        public init(
            distilledIdeaFragment: String,
            captureRationale: String,
            sourceText: String,
            sourceTitle: String? = nil,
            sourceURL: String? = nil,
            thoughtType: ThoughtType,
            sourceType: SourceType = .text,
            daysAgo: Int
        ) {
            self.distilledIdeaFragment = distilledIdeaFragment
            self.captureRationale = captureRationale
            self.sourceText = sourceText
            self.sourceTitle = sourceTitle
            self.sourceURL = sourceURL
            self.thoughtType = thoughtType
            self.sourceType = sourceType
            self.daysAgo = daysAgo
        }
    }

    public let demoProjectName = "Supermemory Hackathon Demo"

    public let fragments: [SeedFragment] = [
        SeedFragment(
            distilledIdeaFragment: "Build a personal memory layer for your browser",
            captureRationale: "This approach turns bookmarks into searchable memory with context about why I saved them",
            sourceText: "Browser extension that indexes everything you browse and makes it searchable with semantic understanding",
            sourceTitle: "Building Memory Layer for Browsers",
            sourceURL: "https://example.com/memory-layer",
            thoughtType: .spark,
            sourceType: .url,
            daysAgo: 30
        ),
        SeedFragment(
            distilledIdeaFragment: "Can local-first AI run on-device for personal knowledge retrieval?",
            captureRationale: "Wondering if small models can do good enough semantic search on a laptop without cloud APIs",
            sourceText: "What are the tradeoffs of on-device vs cloud embeddings for personal knowledge base search? How small can the model be while maintaining good recall?",
            thoughtType: .question,
            sourceType: .text,
            daysAgo: 14
        ),
        SeedFragment(
            distilledIdeaFragment: "Try radial canvas layouts for thought connections",
            captureRationale: "Center-focused radial layout could make thought recovery feel spatial and intuitive rather than linear",
            sourceText: "Mind-mapping tools use radial layouts but they're always manual. What if the layout was deterministic based on relevance?",
            sourceTitle: "Radial Canvas for Thought Recovery",
            thoughtType: .direction,
            sourceType: .snippet,
            daysAgo: 7
        ),
        SeedFragment(
            distilledIdeaFragment: "Supermemory: self-hosted memory infrastructure",
            captureRationale: "This is exactly the infrastructure layer we need — single binary, local embeddings, semantic search out of the box",
            sourceText: "Supermemory is a self-hostable memory server with built-in embeddings and hybrid search. One binary, zero config.",
            sourceTitle: "Supermemory Docs",
            sourceURL: "https://supermemory.ai",
            thoughtType: .lead,
            sourceType: .url,
            daysAgo: 3
        ),
        SeedFragment(
            distilledIdeaFragment: "SwiftData vs CoreData for local-first macOS apps",
            captureRationale: "Reference article comparing persistence approaches — SwiftData is the right choice for a modern Mac app",
            sourceText: "SwiftData provides a Swift-native persistence framework with modern concurrency support and macro-based declarations.",
            sourceTitle: "Modern Persistence on macOS",
            thoughtType: .reference,
            sourceType: .article,
            daysAgo: 45
        ),
        SeedFragment(
            distilledIdeaFragment: "Designing a meaningful 'capture rationale' prompt",
            captureRationale: "The key insight is making the rationale prompt feel like a conversation with Future Me, not a form field",
            sourceText: "Instead of 'Add a description', ask 'Why will Future Me care about this?' This shifts the mental model from documentation to communication across time.",
            thoughtType: .spark,
            sourceType: .text,
            daysAgo: 10
        ),
        SeedFragment(
            distilledIdeaFragment: "What makes an idea 'unfinished' vs just a note?",
            captureRationale: "Unfinishedness is the key differentiator — a finished reference is less revival-worthy than a vague spark",
            sourceText: "Need to define what makes saved thinking feel incomplete: unresolved questions, vague premises, underexplored leads, half-formed directions.",
            thoughtType: .question,
            sourceType: .text,
            daysAgo: 21
        ),
        SeedFragment(
            distilledIdeaFragment: "Use container tags to separate Afterthought memory from other SM data",
            captureRationale: "Tagging strategy: all Afterthought fragments get 'afterthought' and 'user:local' container tags so searches stay scoped",
            sourceText: "Container tag strategy for Supermemory: user:local + afterthought + project:{id} + inbox + demo for isolation",
            thoughtType: .direction,
            sourceType: .text,
            daysAgo: 5
        ),
        SeedFragment(
            distilledIdeaFragment: "Thread Revival animation concept from Apple's Spatial Computing",
            captureRationale: "The particle-trail visual metaphor makes the revival feel like pulling a thread from the past into the present",
            sourceText: "Apple's spatial UI uses particle systems to show connections between objects. A thread-pull animation could make revival visceral.",
            sourceTitle: "Spatial UI Animation Patterns",
            sourceURL: "https://developer.apple.com/design/human-interface-guidelines/spatial-computing",
            thoughtType: .lead,
            sourceType: .url,
            daysAgo: 60
        ),
        SeedFragment(
            distilledIdeaFragment: "Local-first principles for personal knowledge tools",
            captureRationale: "Good reference for designing offline-first: local data ownership, sync as enhancement not requirement",
            sourceText: "Local-first principles: ownership, multiple devices, offline operation, collaboration, longevity. Afterthought fits the ownership+offline pattern perfectly.",
            sourceTitle: "Local-First Principles (Ink & Switch)",
            thoughtType: .reference,
            sourceType: .article,
            daysAgo: 90
        ),
    ]

    public let demoCurrentThoughts: [String] = [
        "I want to build a local memory tool that helps people recover half-baked ideas from saved inspiration.",
        "What if my browser bookmarks could resurface based on what I'm thinking about right now?",
        "The hardest part of capturing ideas is remembering why I saved them in the first place.",
    ]
}
