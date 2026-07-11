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

    public struct SeedProject: Sendable {
        public let name: String
        public let description: String
        public let fragments: [SeedFragment]

        public init(name: String, description: String, fragments: [SeedFragment]) {
            self.name = name
            self.description = description
            self.fragments = fragments
        }
    }

    public struct SeedSession: Sendable {
        public let currentThought: String
        public let revivedFragmentTitles: [String]
        public let daysAgo: Int

        public init(currentThought: String, revivedFragmentTitles: [String], daysAgo: Int) {
            self.currentThought = currentThought
            self.revivedFragmentTitles = revivedFragmentTitles
            self.daysAgo = daysAgo
        }
    }

    public let projects: [SeedProject] = [
        SeedProject(name: "Supermemory Hackathon Demo", description: "Personal memory and knowledge tools", fragments: [
            SeedFragment(
                distilledIdeaFragment: "Build a personal memory layer for your browser",
                captureRationale: "This turns bookmarks into searchable memory with context about why I saved them",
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
                sourceText: "What are the tradeoffs of on-device vs cloud embeddings for personal knowledge base search?",
                thoughtType: .question,
                sourceType: .text,
                daysAgo: 14
            ),
            SeedFragment(
                distilledIdeaFragment: "Try radial canvas layouts for thought connections",
                captureRationale: "Center-focused radial layout could make thought recovery feel spatial rather than linear",
                sourceText: "Mind-mapping tools use radial layouts but they're always manual. What if the layout was deterministic based on relevance?",
                sourceTitle: "Radial Canvas for Thought Recovery",
                thoughtType: .direction,
                sourceType: .snippet,
                daysAgo: 7
            ),
            SeedFragment(
                distilledIdeaFragment: "Supermemory: self-hosted memory infrastructure",
                captureRationale: "Single binary, local embeddings, semantic search out of the box — exactly the layer we need",
                sourceText: "Supermemory is a self-hostable memory server with built-in embeddings and hybrid search. One binary, zero config.",
                sourceTitle: "Supermemory Docs",
                sourceURL: "https://supermemory.ai",
                thoughtType: .lead,
                sourceType: .url,
                daysAgo: 3
            ),
            SeedFragment(
                distilledIdeaFragment: "What makes an idea unfinished vs just a note?",
                captureRationale: "Unfinishedness is the key differentiator — a finished reference is less revival-worthy than a vague spark",
                sourceText: "Unresolved questions, vague premises, underexplored leads, half-formed directions — these are unfinished.",
                thoughtType: .question,
                sourceType: .text,
                daysAgo: 21
            ),
            SeedFragment(
                distilledIdeaFragment: "Use container tags to isolate Afterthought from other SM data",
                captureRationale: "All Afterthought fragments get 'afterthought' and 'user:local' tags so searches stay scoped",
                sourceText: "Container tag strategy: user:local + afterthought + project:{id} + inbox + demo for isolation",
                thoughtType: .direction,
                sourceType: .text,
                daysAgo: 5
            ),
        ]),

        SeedProject(name: "Product Design Explorations", description: "UX patterns and design thinking", fragments: [
            SeedFragment(
                distilledIdeaFragment: "Local-first principles for personal knowledge tools",
                captureRationale: "Designing offline-first: local data ownership, sync as enhancement not requirement",
                sourceText: "Local-first principles: ownership, multiple devices, offline operation, collaboration, longevity.",
                sourceTitle: "Local-First Principles (Ink & Switch)",
                thoughtType: .reference,
                sourceType: .article,
                daysAgo: 90
            ),
            SeedFragment(
                distilledIdeaFragment: "Designing a meaningful capture rationale prompt",
                captureRationale: "Make the rationale feel like a conversation with Future Me, not a form field",
                sourceText: "Ask 'Why will Future Me care about this?' — shifts from documentation to communication across time.",
                thoughtType: .spark,
                sourceType: .text,
                daysAgo: 10
            ),
            SeedFragment(
                distilledIdeaFragment: "Thread Revival animation from Spatial Computing",
                captureRationale: "Particle-trail visual metaphor makes revival feel like pulling a thread from the past into the present",
                sourceText: "Apple's spatial UI uses particle systems to show connections between objects.",
                sourceTitle: "Spatial UI Animation Patterns",
                sourceURL: "https://developer.apple.com/design/human-interface-guidelines/spatial-computing",
                thoughtType: .lead,
                sourceType: .url,
                daysAgo: 60
            ),
            SeedFragment(
                distilledIdeaFragment: "AI writing tools need better thought capture",
                captureRationale: "Current AI tools capture output but not the thinking process. A thought-first layer could bridge that gap.",
                sourceText: "ChatGPT captures the conversation, not the spark that led to the question.",
                sourceURL: "https://example.com/thought-capture-ai",
                thoughtType: .spark,
                sourceType: .url,
                daysAgo: 15
            ),
        ]),
    ]

    public let inboxFragments: [SeedFragment] = [
        SeedFragment(
            distilledIdeaFragment: "SwiftData vs CoreData for local-first macOS apps",
            captureRationale: "SwiftData is the right choice for a modern Mac app with modern concurrency support",
            sourceText: "SwiftData provides Swift-native persistence with macro-based declarations and modern concurrency.",
            sourceTitle: "Modern Persistence on macOS",
            thoughtType: .reference,
            sourceType: .article,
            daysAgo: 45
        ),
        SeedFragment(
            distilledIdeaFragment: "Sketched a homescreen widget for daily prompts",
            captureRationale: "Daily prompt widget could be the entry point for Fast Capture — tap to speak or type",
            sourceText: "Shows one prompt like 'What caught your eye today?', tap to expand into full capture.",
            thoughtType: .spark,
            sourceType: .screenshot,
            daysAgo: 8
        ),
        SeedFragment(
            distilledIdeaFragment: "Why do design tools lack good thought capture?",
            captureRationale: "Figma has commenting but no thought-capture layer. Missed opportunity for design rationale.",
            sourceText: "Every designer has experienced losing the reasoning behind a design decision.",
            sourceTitle: "Design Rationale in Digital Tools",
            thoughtType: .question,
            sourceType: .video,
            daysAgo: 2
        ),
        SeedFragment(
            distilledIdeaFragment: "Found a great thread on memory systems from an indie hacker",
            captureRationale: "Interesting take on building personal memory systems as a solo developer — relevant to our approach",
            sourceText: "Indie hacker built a personal memory system using local embeddings and obsidian-style backlinks.",
            thoughtType: .lead,
            sourceType: .social,
            daysAgo: 1
        ),
    ]

    public let sessions: [SeedSession] = [
        SeedSession(
            currentThought: "I want to build a local memory tool that helps people recover half-baked ideas from saved inspiration.",
            revivedFragmentTitles: [
                "Build a personal memory layer for your browser",
                "Supermemory: self-hosted memory infrastructure",
            ],
            daysAgo: 3
        ),
        SeedSession(
            currentThought: "What if my browser bookmarks could resurface based on what I'm thinking about right now?",
            revivedFragmentTitles: [
                "Try radial canvas layouts for thought connections",
            ],
            daysAgo: 7
        ),
        SeedSession(
            currentThought: "How do we make a capture rationale feel natural instead of like filling out a form?",
            revivedFragmentTitles: [
                "Designing a meaningful capture rationale prompt",
                "AI writing tools need better thought capture",
            ],
            daysAgo: 1
        ),
    ]

    public let demoCurrentThoughts: [String] = [
        "I want to build a local memory tool that helps people recover half-baked ideas from saved inspiration.",
        "What if my browser bookmarks could resurface based on what I'm thinking about right now?",
        "The hardest part of capturing ideas is remembering why I saved them in the first place.",
    ]

    public var fragments: [SeedFragment] {
        projects.flatMap(\.fragments) + inboxFragments
    }

    public let demoProjectName = "Supermemory Hackathon Demo"
}
