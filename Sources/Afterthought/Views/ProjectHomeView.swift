import SwiftUI
import SwiftData
import AfterthoughtCore

struct ProjectHomeView: View {
    let project: Project

    @Environment(\.modelContext) private var modelContext
    @State private var currentThought = ""
    @State private var showFastCapture = false
    @State private var recoverySession: RecoverySession?
    @FocusState private var isCurrentThoughtFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerView
                findEchoesSection
                fastCaptureSection
                recentActivitySection
                recentSessionsSection
            }
            .padding(32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(item: $recoverySession) { session in
            EchoBoardView(session: session)
        }
        .sheet(isPresented: $showFastCapture) {
            FastCaptureView(project: project)
        }
        .onAppear {
            isCurrentThoughtFocused = true
        }
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(project.name)
                .font(.largeTitle)
                .fontWeight(.bold)
            if let desc = project.projectDescription, !desc.isEmpty {
                Text(desc)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var findEchoesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Find Echoes", systemImage: "waveform.badge.magnifyingglass")
                .font(.title3)
                .fontWeight(.semibold)

            Text("Enter what you're thinking about now to find relevant fragments from your past.")
                .font(.callout)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                TextField("What are you thinking about?", text: $currentThought)
                    .textFieldStyle(.roundedBorder)
                    .font(.body)
                    .focused($isCurrentThoughtFocused)
                    .onSubmit(findEchoes)

                Button("Find Echoes") {
                    findEchoes()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return, modifiers: [])
                .disabled(currentThought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding()
        .cardStyle()
    }

    private var fastCaptureSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Fast Capture", systemImage: "plus.circle.dashed")
                .font(.title3)
                .fontWeight(.semibold)

            Button(action: { showFastCapture = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.pencil")
                        .foregroundStyle(.secondary)
                    Text("Capture a thought, link, or snippet")
                        .font(.callout)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(.plain)
            .keyboardShortcut("n", modifiers: [.command])
        }
        .padding()
        .cardStyle()
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Recent Activity", systemImage: "clock.arrow.circlepath")
                .font(.title3)
                .fontWeight(.semibold)

            let recentRevivals = project.sessions
                .flatMap { $0.revivals }
                .sorted { $0.createdAt > $1.createdAt }
                .prefix(5)

            if recentRevivals.isEmpty {
                Text("No recent revivals yet. Start by finding echoes for a current thought.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(Array(recentRevivals), id: \.id) { revival in
                    HStack {
                        Image(systemName: "arrow.triangle.branch")
                            .foregroundStyle(Color.accentColor)
                        let fragmentTitle = revival.fragmentId.flatMap { id in
                            project.fragments.first { $0.id == id }?.distilledIdeaFragment
                        }
                        Text(fragmentTitle ?? "Previous Session")
                            .font(.callout)
                        Spacer()
                        Text(relativeTime(from: revival.createdAt))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                }
            }

            let recentFragments = project.fragments
                .filter { $0.status == FragmentStatus.available.rawValue }
                .sorted { $0.createdAt > $1.createdAt }
                .prefix(5)

            if !recentFragments.isEmpty {
                Text("Recent Fragments")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .padding(.top, 8)

                ForEach(Array(recentFragments), id: \.id) { fragment in
                    HStack {
                        Image(systemName: iconForSourceType(fragment.sourceType))
                            .foregroundStyle(.secondary)
                        Text(fragment.distilledIdeaFragment)
                            .font(.callout)
                            .lineLimit(1)
                        Spacer()
                        Text(fragment.createdAt, style: .date)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private var recentSessionsSection: some View {
        let recentSessions = project.sessions
            .sorted { $0.createdAt > $1.createdAt }
            .prefix(5)

        return VStack(alignment: .leading, spacing: 12) {
            Label("Previous Sessions", systemImage: "waveform.path.ecg")
                .font(.title3)
                .fontWeight(.semibold)

            if recentSessions.isEmpty {
                Text("No previous sessions. Enter a Current Thought and find echoes to start one.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(Array(recentSessions), id: \.id) { session in
                    Button(action: { openSession(session) }) {
                        HStack {
                            Image(systemName: "brain")
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 20)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(session.currentThought)
                                    .font(.callout)
                                    .fontWeight(.medium)
                                    .lineLimit(1)
                                Text("\(session.revivals.count) revived · \(relativeTime(from: session.createdAt))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private func openSession(_ session: RecoverySession) {
        recoverySession = session
    }

    private func relativeTime(from date: Date) -> String {
        let interval = date.timeIntervalSinceNow
        let absInterval = abs(interval)

        if absInterval < 60 {
            return "just now"
        }
        let minutes = Int(absInterval / 60)
        if minutes < 60 {
            return "\(minutes)m ago"
        }
        let hours = minutes / 60
        if hours < 24 {
            return "\(hours)h ago"
        }
        let days = hours / 24
        if days < 30 {
            return "\(days)d ago"
        }
        let months = days / 30
        return "\(months)mo ago"
    }

    private func findEchoes() {
        let thought = currentThought.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !thought.isEmpty else { return }

        let session = RecoverySession(currentThought: thought, project: project)
        session.syncState = SyncState.pendingSync.rawValue
        modelContext.insert(session)
        recoverySession = session

        currentThought = ""
    }

    private func iconForSourceType(_ type: String) -> String {
        switch type {
        case "text": return "text.alignleft"
        case "screenshot": return "camera"
        case "url": return "link"
        case "snippet": return "doc.text"
        case "article": return "newspaper"
        case "social": return "bubble.left.and.bubble.right"
        case "video": return "video"
        default: return "doc"
        }
    }
}

// MARK: - Card Style

private struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color(nsColor: .windowBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondary.opacity(0.15), lineWidth: 0.5)
            )
    }
}

private extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}
