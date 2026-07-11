import SwiftUI
import SwiftData
import AfterthoughtCore

struct EchoBoardView: View {
    let session: RecoverySession

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var echoes: [EchoItem] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var revivedIds: Set<UUID> = []
    @State private var notNowIds: Set<UUID> = []
    @State private var selectedEcho: EchoItem?
    @State private var showDetail = false
    @State private var showRevivalToast = false
    @State private var revivedText = ""

    @State private var canvasOffset: CGSize = .zero
    @State private var echoPositions: [String: CGSize] = [:]
    @State private var draggingEchoId: String?

    private let scoreService = RevivalScoreService()

    var body: some View {
        VStack(spacing: 0) {
            toolbarView

            if isLoading {
                loadingView
            } else if let error = errorMessage {
                errorView(error)
            } else if echoes.isEmpty {
                emptyView
            } else {
                canvasView
            }
        }
        .frame(minWidth: 800, minHeight: 600)
        .sheet(isPresented: $showDetail) {
            if let echo = selectedEcho {
                FragmentDetailSheet(echo: echo)
            }
        }
        .overlay(alignment: .top) {
            if showRevivalToast {
                revivalToast
            }
        }
        .task {
            await searchEchoes()
        }
    }

    // MARK: - Toolbar

    private var toolbarView: some View {
        HStack {
            Button("Close") { dismiss() }

            Text("Echo Board")
                .font(.title2)
                .fontWeight(.semibold)

            Spacer()

            if !echoes.isEmpty {
                Text("\(echoes.count) echoes found")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !revivedIds.isEmpty {
                Text("\(revivedIds.count) revived")
                    .font(.caption)
                    .foregroundStyle(.green)
            }

            if canvasOffset != .zero || !echoPositions.isEmpty {
                Button(action: resetLayout) {
                    Image(systemName: "arrow.counterclockwise")
                        .help("Reset layout")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    // MARK: - States

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Searching for echoes...")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ error: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 36))
                .foregroundStyle(.orange)
            Text("Could not find echoes")
                .font(.title3)
                .fontWeight(.medium)
            Text(error)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Try Again") {
                Task { await searchEchoes() }
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "waveform")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("No echoes found")
                .font(.title3)
                .fontWeight(.medium)
            Text("Your current thought has been saved and may surface echoes in the future as you capture more.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 320)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Canvas

    private var canvasView: some View {
        GeometryReader { geometry in
            let center = CGPoint(
                x: geometry.size.width / 2 + canvasOffset.width,
                y: geometry.size.height / 2 + canvasOffset.height
            )
            let radius = min(geometry.size.width, geometry.size.height) * 0.32

            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(panGesture)

                connectionLines(center: center, radius: radius)
                currentThoughtCard(center: center)
                echoCards(center: center, radius: radius)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Pan Gesture

    private var panGesture: some Gesture {
        DragGesture(minimumDistance: 5)
            .onChanged { value in
                guard draggingEchoId == nil else { return }
                canvasOffset = value.translation
            }
            .onEnded { value in
                guard draggingEchoId == nil else { return }
                withAnimation(.easeOut(duration: 0.2)) {
                    canvasOffset = value.translation
                }
            }
    }

    // MARK: - Connection Lines

    private func connectionLines(center: CGPoint, radius: CGFloat) -> some View {
        ForEach(Array(visibleEchoes.enumerated()), id: \.element.id) { index, echo in
            let angle = angleForIndex(index, total: visibleEchoes.count)
            let echoOffset = echoPositions[echo.id] ?? .zero
            let echoCenter = CGPoint(
                x: center.x + radius * CGFloat(echo.distanceFactor) * cos(angle) + echoOffset.width,
                y: center.y + radius * CGFloat(echo.distanceFactor) * sin(angle) + echoOffset.height
            )

            Path { path in
                path.move(to: center)
                path.addLine(to: echoCenter)
            }
            .stroke(
                style: StrokeStyle(
                    lineWidth: echoedLineWidth(echo),
                    dash: echo.isWeakConnection ? [8, 4] : []
                )
            )
            .foregroundColor(echoLineColor(echo))
        }
    }

    private func echoedLineWidth(_ echo: EchoItem) -> CGFloat {
        if revivedIds.contains(echo.fragmentId) { return 2.5 }
        switch echo.confidenceLabel {
        case .strong: return 2.0
        case .possible: return 1.5
        case .faint: return 1.0
        }
    }

    private func echoLineColor(_ echo: EchoItem) -> Color {
        if revivedIds.contains(echo.fragmentId) { return .green }
        switch echo.confidenceLabel {
        case .strong: return .accentColor
        case .possible: return .orange
        case .faint: return .gray
        }
    }

    // MARK: - Current Thought Card

    private func currentThoughtCard(center: CGPoint) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Current Thought")
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 4))

            Text(session.currentThought)
                .font(.body)
                .fontWeight(.medium)
                .lineLimit(4)
                .frame(maxWidth: 260)
        }
        .padding(20)
        .frame(width: 300, height: 180)
        .background(
            ZStack {
                Color(nsColor: .windowBackgroundColor)
                halftonePattern(color: .black.opacity(0.08), density: 12)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.15), radius: 8, y: 2)
        .position(center)
    }

    // MARK: - Echo Cards

    private func echoCards(center: CGPoint, radius: CGFloat) -> some View {
        ForEach(Array(visibleEchoes.enumerated()), id: \.element.id) { index, echo in
            let angle = angleForIndex(index, total: visibleEchoes.count)
            let echoOffset = echoPositions[echo.id] ?? .zero
            let echoCenter = CGPoint(
                x: center.x + radius * CGFloat(echo.distanceFactor) * cos(angle) + echoOffset.width,
                y: center.y + radius * CGFloat(echo.distanceFactor) * sin(angle) + echoOffset.height
            )

            echoCardView(echo: echo, isRevived: revivedIds.contains(echo.fragmentId))
                .position(echoCenter)
                .gesture(
                    DragGesture(minimumDistance: 5)
                        .onChanged { value in
                            draggingEchoId = echo.id
                        }
                        .onEnded { value in
                            let currentOffset = echoPositions[echo.id] ?? .zero
                            let newOffset = CGSize(
                                width: currentOffset.width + value.translation.width,
                                height: currentOffset.height + value.translation.height
                            )
                            withAnimation(.easeOut(duration: 0.2)) {
                                echoPositions[echo.id] = newOffset
                            }
                            draggingEchoId = nil
                        }
                )
                .onTapGesture {
                    selectedEcho = echo
                    showDetail = true
                }
        }
    }

    @ViewBuilder
    private func echoCardView(echo: EchoItem, isRevived: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(echo.title.isEmpty ? "Echo" : String(echo.title.prefix(20)))
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.2))
                    .foregroundColor(.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                Spacer()
            }

            Text(echo.title)
                .font(.body)
                .fontWeight(.medium)
                .lineLimit(2)

            Text(echo.rationale)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            HStack {
                Spacer()
                Text(echo.thoughtType)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.15))
                    .foregroundColor(.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }

            if isRevived {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                    Text("Revived")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            if !isRevived {
                HStack(spacing: 8) {
                    Button("Revive") {
                        reviveEcho(echo)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)

                    Button("Not Now") {
                        notNowEcho(echo)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding(14)
        .frame(width: 220)
        .background(
            ZStack {
                Color.white
                halftonePattern(color: Color.orange.opacity(0.12), density: 14)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.orange.opacity(0.4), lineWidth: 1)
        )
        .shadow(color: .black.opacity(isRevived ? 0.15 : 0.08), radius: isRevived ? 10 : 4, y: isRevived ? 3 : 1)
        .opacity(echo.confidenceLabel == .faint && !isRevived ? 0.7 : 1.0)
        .scaleEffect(draggingEchoId == echo.id ? 1.05 : 1.0)
        .animation(.easeOut(duration: 0.15), value: draggingEchoId == echo.id)
    }

    // MARK: - Halftone Pattern

    private func halftonePattern(color: Color, density: CGFloat) -> some View {
        Canvas { context, size in
            let spacing = density
            let dotRadius: CGFloat = 1.0

            for x in stride(from: 0, to: size.width, by: spacing) {
                for y in stride(from: 0, to: size.height, by: spacing) {
                    let offset = Int((x / spacing + y / spacing).truncatingRemainder(dividingBy: 2)) == 0
                    if offset {
                        let rect = CGRect(
                            x: x - dotRadius,
                            y: y - dotRadius,
                            width: dotRadius * 2,
                            height: dotRadius * 2
                        )
                        context.fill(Path(ellipseIn: rect), with: .color(color))
                    }
                }
            }
        }
    }

    // MARK: - Toast

    private var revivalToast: some View {
        Text(revivedText)
            .font(.body)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .shadow(radius: 4)
            .padding(.top, 20)
            .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Helpers

    private var visibleEchoes: [EchoItem] {
        echoes.filter { !notNowIds.contains($0.fragmentId) }
    }

    private func angleForIndex(_ index: Int, total: Int) -> CGFloat {
        let startAngle = -CGFloat.pi / 2
        let segment = 2 * CGFloat.pi / CGFloat(max(total, 1))
        return startAngle + segment * CGFloat(index)
    }

    private func resetLayout() {
        withAnimation(.easeOut(duration: 0.3)) {
            canvasOffset = .zero
            echoPositions = [:]
        }
    }

    // MARK: - Actions

    private func reviveEcho(_ echo: EchoItem) {
        let revival = Revival(
            fragmentId: echo.fragmentId,
            recoverySession: session
        )
        modelContext.insert(revival)
        session.revivals.append(revival)

        revivedIds.insert(echo.fragmentId)
        revivedText = "Thread revived into this project."
        showRevivalToast = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation { showRevivalToast = false }
        }

        try? modelContext.save()
    }

    private func notNowEcho(_ echo: EchoItem) {
        notNowIds.insert(echo.fragmentId)
    }

    // MARK: - Search

    private func searchEchoes() async {
        isLoading = true
        errorMessage = nil

        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        var remoteResults: [SearchResult] = []

        do {
            let searchResult = try await client.search(
                query: session.currentThought,
                containerTag: "afterthought",
                limit: 20
            )
            remoteResults = searchResult.results
        } catch {
            // Fall through to local search
        }

        let sessionProjectId = session.project?.id.uuidString ?? ""
        var candidateEchoes: [EchoItem] = []

        if !remoteResults.isEmpty {
            candidateEchoes = buildEchoes(from: remoteResults, sessionProjectId: sessionProjectId)
            await syncSessionToSupermemory(client: client)
        } else {
            let localFragments = fetchLocalFragments()
            candidateEchoes = buildLocalEchoes(from: localFragments, sessionProjectId: sessionProjectId)
        }

        candidateEchoes.sort { $0.confidenceScore > $1.confidenceScore }

        let aboveThreshold = candidateEchoes.filter { $0.confidenceScore >= 0.45 }
        let belowThreshold = candidateEchoes.filter { $0.confidenceScore < 0.45 }

        if aboveThreshold.count >= 3 {
            echoes = Array(aboveThreshold.prefix(5))
        } else if aboveThreshold.count > 0 || !belowThreshold.isEmpty {
            let needed = 5 - aboveThreshold.count
            echoes = Array(aboveThreshold + belowThreshold.prefix(needed))
        }

        isLoading = false
    }

    private func fetchLocalFragments() -> [IdeaFragment] {
        let descriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.status == "Available" },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func buildEchoes(from results: [SearchResult], sessionProjectId: String) -> [EchoItem] {
        var echoes: [EchoItem] = []
        for result in results {
            let fragmentId = result.metadata?["fragment_id"].flatMap { UUID(uuidString: $0) } ?? UUID()
            let thoughtTypeStr = result.metadata?["thought_type"] ?? "Spark"
            let thoughtType = ThoughtType(rawValue: thoughtTypeStr) ?? .spark
            let projectId = result.metadata?["project_id"] ?? ""

            let relevanceScope: ProjectRelevanceScope = projectId == sessionProjectId ?
                .sameProject :
                (projectId.isEmpty ? .inbox : .differentProject)

            let createdDateString = result.metadata?["created_at"] ?? ""
            let daysSinceCreation: Int = {
                if let isoDate = ISO8601DateFormatter().date(from: createdDateString) {
                    return Calendar.current.dateComponents([.day], from: isoDate, to: Date()).day ?? 30
                }
                return 30
            }()

            let score = scoreService.computeScore(from: RevivalScoreInput(
                semanticMatch: result.score ?? 0.5,
                thoughtType: thoughtType,
                projectRelevanceScope: relevanceScope,
                daysSinceLastRevivalOrCreation: daysSinceCreation,
                revivalFeedback: .noFeedback
            ))

            echoes.append(makeEchoItem(
                id: result.effectiveId,
                fragmentId: fragmentId,
                title: result.metadata?["distilled_idea_fragment"] ?? result.effectiveContent,
                captureRationale: result.metadata?["capture_rationale"] ?? result.effectiveContent,
                thoughtType: thoughtType,
                score: score,
                relevanceScope: relevanceScope,
                isSession: result.metadata?["kind"] == "session_memory",
                sourceText: result.effectiveContent,
                sourceTitle: result.metadata?["source_title"],
                sourceURL: result.metadata?["source_url"],
                supermemoryId: result.effectiveId
            ))
        }
        return echoes
    }

    private func buildLocalEchoes(from fragments: [IdeaFragment], sessionProjectId: String) -> [EchoItem] {
        let queryWords = session.currentThought.lowercased()
            .split(whereSeparator: { !$0.isLetter })
            .filter { $0.count > 2 }

        guard !queryWords.isEmpty else { return [] }

        var scored: [(IdeaFragment, Int, Double)] = []

        for fragment in fragments {
            let searchable = "\(fragment.distilledIdeaFragment) \(fragment.captureRationale) \(fragment.sourceText ?? "")"
                .lowercased()
            let matchCount = queryWords.filter { searchable.contains($0) }.count

            guard matchCount > 0 else { continue }

            let matchRatio = Double(matchCount) / Double(queryWords.count)
            let thoughtType = ThoughtType(rawValue: fragment.thoughtType) ?? .spark
            let projectId = fragment.project?.id.uuidString ?? ""

            let relevanceScope: ProjectRelevanceScope = projectId == sessionProjectId ?
                .sameProject :
                (projectId.isEmpty ? .inbox : .differentProject)

            let daysSince = Calendar.current.dateComponents([.day], from: fragment.createdAt, to: Date()).day ?? 30

            let score = scoreService.computeScore(from: RevivalScoreInput(
                semanticMatch: matchRatio,
                thoughtType: thoughtType,
                projectRelevanceScope: relevanceScope,
                daysSinceLastRevivalOrCreation: daysSince,
                revivalFeedback: .noFeedback
            ))

            scored.append((fragment, matchCount, score))
        }

        scored.sort { $0.2 > $1.2 }

        return scored.prefix(10).map { (fragment, _, score) in
            let thoughtType = ThoughtType(rawValue: fragment.thoughtType) ?? .spark
            let projectId = fragment.project?.id.uuidString ?? ""
            let relevanceScope: ProjectRelevanceScope = projectId == sessionProjectId ?
                .sameProject :
                (projectId.isEmpty ? .inbox : .differentProject)

            return makeEchoItem(
                id: fragment.id.uuidString,
                fragmentId: fragment.id,
                title: fragment.distilledIdeaFragment,
                captureRationale: fragment.captureRationale,
                thoughtType: thoughtType,
                score: score,
                relevanceScope: relevanceScope,
                isSession: false,
                sourceText: fragment.sourceText ?? "",
                sourceTitle: fragment.sourceTitle,
                sourceURL: fragment.sourceURL,
                supermemoryId: nil
            )
        }
    }

    private func makeEchoItem(
        id: String,
        fragmentId: UUID,
        title: String,
        captureRationale: String,
        thoughtType: ThoughtType,
        score: Double,
        relevanceScope: ProjectRelevanceScope,
        isSession: Bool,
        sourceText: String,
        sourceTitle: String?,
        sourceURL: String?,
        supermemoryId: String?
    ) -> EchoItem {
        let label = scoreService.confidenceLabel(for: score)
        let explanation = scoreService.generateExplanation(
            score: score,
            thoughtType: thoughtType,
            captureRationale: captureRationale,
            projectRelevanceScope: relevanceScope,
            sharedTopics: [session.currentThought]
        )

        let distanceFactor: Double
        switch label {
        case .strong: distanceFactor = 0.6
        case .possible: distanceFactor = 0.8
        case .faint: distanceFactor = 1.0
        }

        let isWeakConnection: Bool
        switch label {
        case .strong: isWeakConnection = false
        case .possible: isWeakConnection = false
        case .faint: isWeakConnection = true
        }

        return EchoItem(
            id: id,
            fragmentId: fragmentId,
            title: title,
            rationale: explanation,
            thoughtType: thoughtType.rawValue,
            confidenceLabel: label,
            confidenceScore: score,
            distanceFactor: distanceFactor,
            isWeakConnection: isWeakConnection,
            isSessionMemory: isSession,
            sourceText: sourceText,
            sourceTitle: sourceTitle,
            sourceURL: sourceURL,
            supermemoryId: supermemoryId
        )
    }

    private func syncSessionToSupermemory(client: SupermemoryClient) async {
        let projectId = session.project?.id.uuidString ?? ""
        let projectName = session.project?.name ?? ""
        let containerTag = "afterthought"

        let metadata: [String: String] = [
            "kind": "session_memory",
            "session_id": session.id.uuidString,
            "project_id": projectId,
            "project_name": projectName,
            "status": "available",
            "demo": session.project?.isDemo == true ? "true" : "false",
            "created_at": ISO8601DateFormatter().string(from: session.createdAt),
        ]

        do {
            let response = try await client.addDocument(
                content: session.currentThought,
                containerTag: containerTag,
                customId: "session_\(session.id.uuidString)",
                metadata: metadata
            )
            session.supermemoryId = response.id
            session.syncState = SyncState.synced.rawValue
        } catch {
            session.syncState = SyncState.syncFailed.rawValue
        }

        await MainActor.run {
            try? modelContext.save()
        }
    }
}

// MARK: - EchoItem

struct EchoItem: Identifiable, Sendable {
    let id: String
    let fragmentId: UUID
    let title: String
    let rationale: String
    let thoughtType: String
    let confidenceLabel: ConfidenceLabel
    let confidenceScore: Double
    let distanceFactor: Double
    let isWeakConnection: Bool
    let isSessionMemory: Bool
    let sourceText: String?
    let sourceTitle: String?
    let sourceURL: String?
    let supermemoryId: String?

    var confidenceColor: Color {
        switch confidenceLabel {
        case .strong: return .accentColor
        case .possible: return .orange
        case .faint: return .secondary
        }
    }
}

// MARK: - Fragment Detail Sheet

struct FragmentDetailSheet: View {
    let echo: EchoItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Fragment Detail")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                Button("Close") { dismiss() }
            }

            detailRow("Distilled Fragment", echo.title)
            detailRow("Rationale", echo.rationale)
            detailRow("Confidence", echo.confidenceLabel.rawValue)
            detailRow("Score", String(format: "%.2f", echo.confidenceScore))
            detailRow("Thought Type", echo.thoughtType)
            detailRow("Session Memory", echo.isSessionMemory ? "Yes" : "No")

            if let title = echo.sourceTitle {
                detailRow("Source Title", title)
            }
            if let url = echo.sourceURL {
                detailRow("Source URL", url)
            }
            if let text = echo.sourceText {
                detailRow("Source Text", text)
            }
            if let smId = echo.supermemoryId {
                detailRow("Supermemory ID", smId)
            }

            Spacer()
        }
        .padding()
        .frame(width: 420, height: 500)
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body)
                .textSelection(.enabled)
        }
    }
}
