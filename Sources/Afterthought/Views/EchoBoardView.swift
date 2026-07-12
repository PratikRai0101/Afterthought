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
    @State private var canvasOffsetEnd: CGSize = .zero
    @State private var echoPositions: [String: CGSize] = [:]
    @State private var echoPositionsEnd: [String: CGSize] = [:]
    @State private var draggingEchoId: String?
    @State private var isDraggingEcho = false
    @State private var revivingEchoId: String?
    @State private var particleProgress: CGFloat?
    @State private var particleEchoId: String?
    @State private var isCurrentThoughtPulsing = false
    @State private var canvasScale: CGFloat = 1.0
    @State private var canvasScaleEnd: CGFloat = 1.0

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
        .frame(minWidth: 1100, minHeight: 750)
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
        .onExitCommand {
            dismiss()
        }
    }

    // MARK: - Toolbar

    private var toolbarView: some View {
        HStack(spacing: 16) {
            Button("Close") { dismiss() }
                .keyboardShortcut(.escape, modifiers: [])
                .buttonStyle(.plain)
                .foregroundColor(.secondary)

            Text("Echo Board")
                .font(.system(size: 16, weight: .semibold))

            Spacer()

            if !echoes.isEmpty {
                Text("\(echoes.count) echoes found")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }

            if !revivedIds.isEmpty {
                Text("\(revivedIds.count) revived")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.green)
            }

            if canvasOffsetEnd != .zero || !echoPositionsEnd.isEmpty || canvasScaleEnd != 1.0 {
                Button(action: resetLayout) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 12))
                        .help("Reset layout")
                }
                .keyboardShortcut("0", modifiers: [.command])
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
            }

            if canvasScale != 1.0 {
                Text("\(Int(canvasScale * 100))%")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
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
                x: geometry.size.width / 2,
                y: min(max(geometry.size.height * 0.2, 150), 220)
            )

            ZStack {
                Color(nsColor: .windowBackgroundColor)

                ZStack {
                    connectionLines(center: center, canvasSize: geometry.size)
                    revivalParticle(center: center, canvasSize: geometry.size)
                    currentThoughtCard(center: center)
                    echoCards(center: center, canvasSize: geometry.size)
                }
                .scaleEffect(canvasScale, anchor: .center)
                .offset(canvasOffset)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .simultaneousGesture(panGesture)
            .simultaneousGesture(magnifyGesture)
        }
    }

    // MARK: - Revival Particle

    @ViewBuilder
    private func revivalParticle(center: CGPoint, canvasSize: CGSize) -> some View {
        if let echoId = particleEchoId,
           let progress = particleProgress,
           let index = visibleEchoes.firstIndex(where: { $0.id == echoId }) {
            let echo = visibleEchoes[index]
            let echoCenter = positionedEchoCenter(
                index: index,
                total: visibleEchoes.count,
                echo: echo,
                center: center,
                canvasSize: canvasSize
            )

            let particleX = center.x + (echoCenter.x - center.x) * progress
            let particleY = center.y + (echoCenter.y - center.y) * progress

            Circle()
                .fill(Color.accentColor)
                .frame(width: 6, height: 6)
                .shadow(color: Color.accentColor.opacity(0.6), radius: 4)
                .position(x: particleX, y: particleY)
        }
    }

    // MARK: - Pan Gesture

    private var panGesture: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                guard !isDraggingEcho else { return }
                canvasOffset = CGSize(
                    width: canvasOffsetEnd.width + value.translation.width,
                    height: canvasOffsetEnd.height + value.translation.height
                )
            }
            .onEnded { value in
                guard !isDraggingEcho else { return }
                canvasOffsetEnd = CGSize(
                    width: canvasOffsetEnd.width + value.translation.width,
                    height: canvasOffsetEnd.height + value.translation.height
                )
                canvasOffset = canvasOffsetEnd
            }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture(minimumScaleDelta: 0.05)
            .onChanged { value in
                let newScale = min(max(canvasScaleEnd * value.magnification, 0.4), 2.0)
                canvasScale = newScale
            }
            .onEnded { value in
                canvasScaleEnd = min(max(canvasScaleEnd * value.magnification, 0.4), 2.0)
                canvasScale = canvasScaleEnd
            }
    }

    // MARK: - Connection Lines

    private func connectionLines(center: CGPoint, canvasSize: CGSize) -> some View {
        ForEach(Array(visibleEchoes.enumerated()), id: \.element.id) { index, echo in
            let echoCenter = positionedEchoCenter(
                index: index,
                total: visibleEchoes.count,
                echo: echo,
                center: center,
                canvasSize: canvasSize
            )

            ConnectionLine(
                from: center,
                to: echoCenter,
                lineWidth: echoedLineWidth(echo),
                color: echoLineColor(echo),
                isDashed: echo.isWeakConnection,
                isDragging: draggingEchoId == echo.id,
                isReviving: revivingEchoId == echo.id
            )
        }
    }

    private func echoedLineWidth(_ echo: EchoItem) -> CGFloat {
        if revivedIds.contains(echo.fragmentId) { return 3.0 }
        switch echo.confidenceLabel {
        case .strong: return 2.5
        case .possible: return 2.0
        case .faint: return 2.0
        }
    }

    private func echoLineColor(_ echo: EchoItem) -> Color {
        if revivedIds.contains(echo.fragmentId) { return .green }
        switch echo.confidenceLabel {
        case .strong: return .accentColor
        case .possible: return .orange
        case .faint: return Color.accentColor.opacity(0.4)
        }
    }

    // MARK: - Current Thought Card

    private func currentThoughtCard(center: CGPoint) -> some View {
        ZStack(alignment: .topLeading) {
            currentThoughtHalftoneBackground
                .opacity(0.25)

            VStack(alignment: .leading, spacing: 14) {
                Text("Current Thought")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 140, height: 28)
                    .background(Color.white)
                    .overlay(Rectangle().stroke(Color.black, lineWidth: 1.5))

                Text(session.currentThought.isEmpty ? "No current thought captured" : session.currentThought)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.black)
                    .lineLimit(4)
                    .padding(10)
                    .frame(width: 340, height: 96, alignment: .topLeading)
                    .background(Color.white)
                    .overlay(Rectangle().stroke(Color.black, lineWidth: 1.5))
            }
            .padding(.leading, 32)
            .padding(.top, 26)
        }
        .frame(width: 460, height: 210)
        .background(Color.white)
        .overlay(Rectangle().stroke(Color.black.opacity(0.7), lineWidth: 1))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
        .scaleEffect(isCurrentThoughtPulsing ? 1.03 : 1.0)
        .position(center)
        .animation(isCurrentThoughtPulsing ? .easeInOut(duration: 0.6).repeatCount(2, autoreverses: true) : .default, value: isCurrentThoughtPulsing)
    }

    private var currentThoughtHalftoneBackground: some View {
        Canvas { context, size in
            let spacing: CGFloat = 4
            let baseRadius: CGFloat = 1.2

            for x in stride(from: 0, to: size.width, by: spacing) {
                for y in stride(from: 0, to: size.height, by: spacing) {
                    let nx = x / size.width
                    let ny = y / size.height

                    let blob1 = exp(-((nx - 0.7) * (nx - 0.7) + (ny - 0.2) * (ny - 0.2)) * 15)
                    let blob2 = exp(-((nx - 0.2) * (nx - 0.2) + (ny - 0.7) * (ny - 0.7)) * 12)
                    let blob3 = exp(-((nx - 0.85) * (nx - 0.85) + (ny - 0.65) * (ny - 0.65)) * 18)
                    let blob4 = exp(-((nx - 0.1) * (nx - 0.1) + (ny - 0.3) * (ny - 0.3)) * 10)
                    let blob5 = exp(-((nx - 0.5) * (nx - 0.5) + (ny - 0.9) * (ny - 0.9)) * 14)

                    let density = blob1 + blob2 + blob3 + blob4 + blob5

                    let rowNoise = sin(y * 0.4 + x * 0.15) * 0.12
                    let colNoise = cos(x * 0.3) * 0.08

                    let totalDensity = density + rowNoise + colNoise

                    guard totalDensity > 0.04 else { continue }

                    let radius = baseRadius * min(totalDensity * 2.2, 1.8)

                    guard radius > 0.15 else { continue }

                    let jitterX = sin(y * 0.5) * 1.0
                    let jitterY = cos(x * 0.45) * 1.0

                    let rect = CGRect(
                        x: x + jitterX - radius,
                        y: y + jitterY - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                    context.fill(Path(ellipseIn: rect), with: .color(.black))
                }
            }
        }
    }

    // MARK: - Echo Cards

    private func echoCards(center: CGPoint, canvasSize: CGSize) -> some View {
        ForEach(Array(visibleEchoes.enumerated()), id: \.element.id) { index, echo in
            let echoCenter = positionedEchoCenter(
                index: index,
                total: visibleEchoes.count,
                echo: echo,
                center: center,
                canvasSize: canvasSize
            )

            EchoCardView(
                echo: echo,
                isRevived: revivedIds.contains(echo.fragmentId),
                isReviving: revivingEchoId == echo.id,
                isDragging: draggingEchoId == echo.id,
                onNotNow: { notNowEcho(echo) },
                onDetails: {
                    selectedEcho = echo
                    showDetail = true
                },
                onRevive: { reviveEcho(echo) }
            )
            .position(echoCenter)
            .highPriorityGesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { value in
                        isDraggingEcho = true
                        draggingEchoId = echo.id
                        let startingOffset = echoPositionsEnd[echo.id] ?? .zero
                        echoPositions[echo.id] = CGSize(
                            width: startingOffset.width + value.translation.width,
                            height: startingOffset.height + value.translation.height
                        )
                    }
                    .onEnded { value in
                        let startingOffset = echoPositionsEnd[echo.id] ?? .zero
                        let newOffset = CGSize(
                            width: startingOffset.width + value.translation.width,
                            height: startingOffset.height + value.translation.height
                        )
                        echoPositionsEnd[echo.id] = newOffset
                        echoPositions[echo.id] = newOffset
                        draggingEchoId = nil
                        isDraggingEcho = false
                    }
            )
            .onTapGesture {
                guard !isDraggingEcho else { return }
                selectedEcho = echo
                showDetail = true
            }
        }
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

    private func positionedEchoCenter(
        index: Int,
        total: Int,
        echo: EchoItem,
        center: CGPoint,
        canvasSize: CGSize
    ) -> CGPoint {
        let cardHeight: CGFloat = 300
        let horizontalOuter = min(max(canvasSize.width * 0.31, 300), 520)
        let horizontalInner = min(max(canvasSize.width * 0.22, 260), 340)
        let topRowY = min(max(center.y + 280, 360), max(360, canvasSize.height - cardHeight - 190))
        let bottomRowY = min(topRowY + 310, canvasSize.height - cardHeight / 2 - 24)

        let pointsByCount: [[CGPoint]] = [
            [],
            [CGPoint(x: center.x, y: topRowY)],
            [CGPoint(x: center.x - horizontalOuter, y: topRowY), CGPoint(x: center.x + horizontalOuter, y: topRowY)],
            [CGPoint(x: center.x - horizontalOuter, y: topRowY), CGPoint(x: center.x + horizontalOuter, y: topRowY), CGPoint(x: center.x, y: bottomRowY)],
            [CGPoint(x: center.x - horizontalOuter, y: topRowY), CGPoint(x: center.x + horizontalOuter, y: topRowY), CGPoint(x: center.x - horizontalInner, y: bottomRowY), CGPoint(x: center.x + horizontalInner, y: bottomRowY)],
            [CGPoint(x: center.x - horizontalOuter, y: topRowY), CGPoint(x: center.x + horizontalOuter, y: topRowY), CGPoint(x: center.x - horizontalInner, y: bottomRowY), CGPoint(x: center.x + horizontalInner, y: bottomRowY), CGPoint(x: center.x, y: bottomRowY)]
        ]

        let basePoint = pointsByCount[min(max(total, 1), 5)][min(index, 4)]
        let userOffset = echoPositions[echo.id] ?? .zero
        return CGPoint(
            x: basePoint.x + userOffset.width,
            y: basePoint.y + userOffset.height
        )
    }

    private func resetLayout() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            canvasOffset = .zero
            canvasOffsetEnd = .zero
            canvasScale = 1.0
            canvasScaleEnd = 1.0
            echoPositions = [:]
            echoPositionsEnd = [:]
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

        let echoId = echo.id

        // Phase 1: Card lifts with glow
        withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
            revivingEchoId = echoId
        }

        // Phase 2: Particle launches from echo toward center
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            particleEchoId = echoId
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                particleProgress = 0.6
            }
            // Current thought starts pulsing
            withAnimation(.easeInOut(duration: 0.6).repeatCount(2, autoreverses: true)) {
                isCurrentThoughtPulsing = true
            }
        }

        // Phase 3: Particle reaches center, card snaps closer, show revived
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                particleProgress = 1.0
            }

            revivedIds.insert(echo.fragmentId)
            revivedText = "Thread revived into this project."
            showRevivalToast = true

            // Snap the echo card position closer to center
            let snapOffset = echoPositions[echoId] ?? .zero
            echoPositionsEnd[echoId] = CGSize(
                width: snapOffset.width,
                height: snapOffset.height - 80
            )
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6, blendDuration: 0.2)) {
                echoPositions[echoId] = CGSize(
                    width: snapOffset.width,
                    height: snapOffset.height - 80
                )
            }
        }

        // Phase 4: Reset animation states
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.easeOut(duration: 0.2)) {
                revivingEchoId = nil
                particleEchoId = nil
                particleProgress = nil
                isCurrentThoughtPulsing = false
            }
        }

        // Toast dismiss
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                showRevivalToast = false
            }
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

        let localFragments = fetchLocalFragments()
        let exactLocalFragments = localFragments.filter { fragmentMatchesAllQueryWords($0) }

        if !exactLocalFragments.isEmpty {
            candidateEchoes = buildLocalEchoes(from: exactLocalFragments, sessionProjectId: sessionProjectId)
        } else {
            if !remoteResults.isEmpty {
                candidateEchoes = buildEchoes(from: remoteResults, sessionProjectId: sessionProjectId)
                await syncSessionToSupermemory(client: client)
            }

            let localEchoes = buildLocalEchoes(from: localFragments, sessionProjectId: sessionProjectId)
            for localEcho in localEchoes where !candidateEchoes.contains(where: { $0.fragmentId == localEcho.fragmentId }) {
                candidateEchoes.append(localEcho)
            }
        }

        candidateEchoes.sort { $0.confidenceScore > $1.confidenceScore }

        echoes = Array(candidateEchoes
            .filter { $0.confidenceScore >= 0.45 }
            .prefix(5))

        isLoading = false
    }

    private func fetchLocalFragments() -> [IdeaFragment] {
        let descriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.status == "Available" },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func searchableWords(in text: String) -> [String.SubSequence] {
        text.lowercased()
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .filter { $0.count > 2 }
    }

    private func fragmentMatchesAllQueryWords(_ fragment: IdeaFragment) -> Bool {
        let queryWords = searchableWords(in: session.currentThought)
        guard queryWords.count >= 2 else { return false }

        let searchable = "\(fragment.distilledIdeaFragment) \(fragment.captureRationale) \(fragment.sourceText ?? "") \(fragment.sourceTitle ?? "") \(fragment.sourceURL ?? "")"
            .lowercased()
        return queryWords.allSatisfy { searchable.contains($0) }
    }

    private func buildEchoes(from results: [SearchResult], sessionProjectId: String) -> [EchoItem] {
        var echoes: [EchoItem] = []
        for result in results {
            guard result.metadata?["kind"] == "idea_fragment" else { continue }
            let fragmentId = result.metadata?["fragment_id"].flatMap { UUID(uuidString: $0) } ?? UUID()
            let thoughtTypeStr = result.metadata?["thought_type"] ?? "Spark"
            let thoughtType = ThoughtType(rawValue: thoughtTypeStr) ?? .spark
            let projectId = result.metadata?["project_id"] ?? ""

            let relevanceScope: ProjectRelevanceScope = projectId == sessionProjectId ?
                .sameProject :
                (projectId.isEmpty ? .inbox : .differentProject)

            guard (result.score ?? 0) >= 0.35 else { continue }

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
                screenshotPath: result.metadata?["screenshot_path"].flatMap { $0.isEmpty ? nil : $0 } ?? localScreenshotPath(for: fragmentId),
                supermemoryId: result.effectiveId,
                sourceType: result.metadata?["source_type"]
            ))
        }
        return echoes
    }

    private func buildLocalEchoes(from fragments: [IdeaFragment], sessionProjectId: String) -> [EchoItem] {
        let queryWords = searchableWords(in: session.currentThought)

        guard !queryWords.isEmpty else { return [] }

        var scored: [(IdeaFragment, Int, Double)] = []

        for fragment in fragments {
            let searchable = "\(fragment.distilledIdeaFragment) \(fragment.captureRationale) \(fragment.sourceText ?? "")"
                .lowercased()
            let matchCount = queryWords.filter { searchable.contains($0) }.count
            let semanticMatch = Double(matchCount) / Double(queryWords.count)

            guard semanticMatch >= 0.5 else { continue }
            let thoughtType = ThoughtType(rawValue: fragment.thoughtType) ?? .spark
            let projectId = fragment.project?.id.uuidString ?? ""

            let relevanceScope: ProjectRelevanceScope = projectId == sessionProjectId ?
                .sameProject :
                (projectId.isEmpty ? .inbox : .differentProject)

            let daysSince = Calendar.current.dateComponents([.day], from: fragment.createdAt, to: Date()).day ?? 30

            let score = scoreService.computeScore(from: RevivalScoreInput(
                semanticMatch: semanticMatch,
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
                screenshotPath: fragment.screenshotPath,
                supermemoryId: nil,
                sourceType: fragment.sourceType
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
        screenshotPath: String?,
        supermemoryId: String?,
        sourceType: String? = nil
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
            screenshotPath: screenshotPath,
            supermemoryId: supermemoryId,
            sourceType: sourceType
        )
    }

    private func localScreenshotPath(for fragmentId: UUID) -> String? {
        let descriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.id == fragmentId }
        )
        return try? modelContext.fetch(descriptor).first?.screenshotPath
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

// MARK: - Connection Line Component

private struct ConnectionLine: View {
    let from: CGPoint
    let to: CGPoint
    let lineWidth: CGFloat
    let color: Color
    let isDashed: Bool
    let isDragging: Bool
    let isReviving: Bool

    var body: some View {
        Path { path in
            path.move(to: from)
            path.addLine(to: to)
        }
        .stroke(
            style: StrokeStyle(
                lineWidth: isReviving ? lineWidth + 2 : (isDragging ? lineWidth + 1 : lineWidth),
                lineCap: .round,
                dash: isDashed ? [8, 5] : []
            )
        )
        .foregroundColor(isReviving ? Color.accentColor.opacity(0.9) : color.opacity(isDragging ? 1.0 : 0.85))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isDragging)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isReviving)
    }
}

// MARK: - Echo Card Component

private struct EchoCardView: View {
    let echo: EchoItem
    let isRevived: Bool
    let isReviving: Bool
    let isDragging: Bool
    let onNotNow: () -> Void
    let onDetails: () -> Void
    let onRevive: () -> Void

    @State private var hoveredButton: Int?

    private var accentColor: Color {
        echo.isSessionMemory ? Color(red: 0.3, green: 0.4, blue: 0.9) : .orange
    }

    private var scale: CGFloat {
        isDragging ? 1.08 : (isReviving ? 1.12 : 1.0)
    }

    private var shadowRadius: CGFloat {
        isDragging ? 16 : (isRevived ? 10 : (isReviving ? 20 : 4))
    }

    private var shadowOpacity: Double {
        isDragging ? 0.25 : (isRevived ? 0.15 : (isReviving ? 0.35 : 0.08))
    }

    private var yOffset: CGFloat {
        isDragging ? -4 : (isReviving ? -8 : 0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .top) {
                screenshotArea

                HStack(spacing: 10) {
                    MorphButton(color: .red, label: "Not Now", isRevived: false, index: 0, hoveredButton: $hoveredButton, action: onNotNow)
                    MorphButton(color: .yellow, label: "Details", isRevived: false, index: 1, hoveredButton: $hoveredButton, action: onDetails)
                    MorphButton(color: .green, label: "Revive", isRevived: isRevived, index: 2, hoveredButton: $hoveredButton, action: onRevive)
                }
                .padding(.top, 10)
            }
            .frame(height: 115)
            .overlay(Rectangle().stroke(accentColor.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 3])))

            if echo.isSessionMemory {
                HStack(spacing: 4) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 9))
                        .foregroundColor(accentColor)
                    Text("Previous Session")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(accentColor)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(accentColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 4))
            }

            Text(echo.rationale)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(accentColor)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(accentColor, lineWidth: 1.5))

            Text(echo.title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)
                .lineLimit(2)

            Text(echo.sourceText ?? echo.rationale)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

            Spacer(minLength: 0)

            HStack {
                if echo.isSessionMemory {
                    Text("Session")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(accentColor, lineWidth: 1.5))
                } else {
                    Text(echo.thoughtType)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(accentColor, lineWidth: 1.5))
                }

                if isRevived {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                }
            }
        }
        .padding(12)
        .frame(width: 220, height: 300)
        .background(Color.white)
        .overlay(Rectangle().stroke(accentColor, style: StrokeStyle(lineWidth: isDragging ? 2 : 1.5, dash: [4, 3])))
        .shadow(color: accentColor.opacity(0.2), radius: shadowRadius, y: isDragging ? 6 : 2)
        .scaleEffect(scale)
        .offset(y: yOffset)
        .opacity(echo.confidenceLabel == .faint && !isRevived ? 0.75 : 1.0)
    }

    @ViewBuilder
    private var screenshotArea: some View {
        ZStack(alignment: .bottomTrailing) {
            if echo.sourceType == "video", let thumbnailURL = youtubeThumbnailURL(from: echo.sourceURL) {
                AsyncImage(url: thumbnailURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        youtubeFallback
                    case .empty:
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    @unknown default:
                        youtubeFallback
                    }
                }
                .frame(height: 115)
                .clipped()
            } else if let path = echo.screenshotPath, let image = NSImage(contentsOfFile: path) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 115)
                    .clipped()
            } else if let thumbnailURL = youtubeThumbnailURL(from: echo.sourceURL) {
                AsyncImage(url: thumbnailURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        youtubeFallback
                    case .empty:
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    @unknown default:
                        youtubeFallback
                    }
                }
                .frame(height: 115)
                .clipped()
            } else if let sourceURL = echo.sourceURL {
                urlPreviewArtwork(for: sourceURL)
                    .frame(height: 115)
            } else {
                ZStack {
                    accentColor.opacity(0.12)
                    dotHalftoneCanvas(color: accentColor)
                        .opacity(0.6)
                }
                .frame(height: 115)
            }

            if let sourceType = echo.sourceType {
                HStack(spacing: 4) {
                    Image(systemName: badgeIcon(for: sourceType))
                        .font(.system(size: 8, weight: .bold))
                    Text(badgeText(for: sourceType))
                        .font(.system(size: 8, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.black.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .padding(6)
            }
        }
        .frame(height: 115)
    }

    private func urlPreviewArtwork(for sourceURL: String) -> some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: [accentColor.opacity(0.22), Color.white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            dotHalftoneCanvas(color: accentColor)
                .opacity(0.35)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    if let faviconURL = faviconURL(from: sourceURL) {
                        AsyncImage(url: faviconURL) { phase in
                            switch phase {
                            case .success(let image):
                                image.resizable().scaledToFit()
                            default:
                                Image(systemName: "link")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(accentColor)
                            }
                        }
                        .frame(width: 26, height: 26)
                        .padding(5)
                        .background(Color.white.opacity(0.82))
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(displayHost(for: sourceURL))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.black)
                            .lineLimit(1)
                        Text("Web reference")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.black.opacity(0.58))
                            .lineLimit(1)
                    }
                }

                Text(displayPath(for: sourceURL))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.black.opacity(0.72))
                    .lineLimit(2)
            }
            .padding(12)
        }
        .clipped()
    }

    private var youtubeFallback: some View {
        ZStack {
            Color.black.opacity(0.86)
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 34))
                .foregroundStyle(.red)
        }
    }

    private func badgeIcon(for sourceType: String) -> String {
        switch sourceType {
        case "video": return "play.fill"
        case "screenshot": return "camera.fill"
        case "url", "article", "social": return "link"
        default: return "doc.text"
        }
    }

    private func badgeText(for sourceType: String) -> String {
        switch sourceType {
        case "video": return "Video"
        case "screenshot": return "Screenshot"
        case "article": return "Article"
        case "social": return "Social"
        case "url": return "URL"
        default: return sourceType.capitalized
        }
    }

    private func faviconURL(from value: String) -> URL? {
        guard let encoded = value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return nil }
        return URL(string: "https://www.google.com/s2/favicons?sz=128&domain_url=\(encoded)")
    }

    private func displayHost(for value: String) -> String {
        guard let host = URL(string: value)?.host else { return "Saved link" }
        return host.replacingOccurrences(of: "www.", with: "")
    }

    private func displayPath(for value: String) -> String {
        guard let url = URL(string: value) else { return value }
        let decodedPath = url.path.removingPercentEncoding ?? url.path
        let cleaned = decodedPath
            .split(separator: "/")
            .last?
            .replacingOccurrences(of: "_", with: " ")
        return cleaned?.isEmpty == false ? cleaned! : url.absoluteString
    }

    private func youtubeThumbnailURL(from value: String?) -> URL? {
        guard let value, let url = URL(string: value), let host = url.host?.lowercased() else { return nil }
        let id: String?
        if host == "youtu.be" {
            id = url.pathComponents.dropFirst().first
        } else if host == "youtube.com" || host.hasSuffix(".youtube.com") {
            if url.path == "/watch" {
                id = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                    .queryItems?
                    .first { $0.name == "v" }?
                    .value
            } else if url.pathComponents.count >= 3,
                      ["shorts", "embed", "live"].contains(url.pathComponents[1]) {
                id = url.pathComponents[2]
            } else {
                id = nil
            }
        } else {
            id = nil
        }
        guard let id, !id.isEmpty else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(id)/hqdefault.jpg")
    }

    private func dotHalftoneCanvas(color: Color) -> some View {
        Canvas { context, size in
            let baseSpacing: CGFloat = 6
            let baseDotRadius: CGFloat = 1.8

            for x in stride(from: 0, to: size.width, by: baseSpacing) {
                for y in stride(from: 0, to: size.height, by: baseSpacing) {
                    let noise = sin(x * 0.06) * cos(y * 0.08) + sin(x * 0.04 + y * 0.05)
                    let rowJitter = sin(y * 0.18) * 0.4

                    guard noise + rowJitter > -0.2 else { continue }

                    let radiusVariation = (noise + 1.0) * 0.5
                    let radius = baseDotRadius * radiusVariation

                    guard radius > 0.25 else { continue }

                    let xOffset = cos(y * 0.25) * 1.5
                    let yOffset = sin(x * 0.22) * 1.5

                    let rect = CGRect(
                        x: x + xOffset - radius,
                        y: y + yOffset - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                    context.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
        }
    }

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
}

// MARK: - Morph Button

private struct MorphButton: View {
    let color: Color
    let label: String
    let isRevived: Bool
    let index: Int
    @Binding var hoveredButton: Int?
    let action: () -> Void

    @State private var isHovering = false

    private let dotSize: CGFloat = 14
    private let pillHeight: CGFloat = 24

    private var isAnyHovered: Bool { hoveredButton != nil }
    private var isThisHovered: Bool { hoveredButton == index }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 0) {
                Circle()
                    .fill(color)
                    .frame(width: dotSize, height: dotSize)
                    .overlay(Circle().stroke(Color.black.opacity(0.2), lineWidth: 0.5))

                if isThisHovered {
                    Text(label)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .padding(.horizontal, 6)
                        .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }
            }
            .frame(height: dotSize)
            .frame(minWidth: dotSize, idealWidth: isThisHovered ? nil : dotSize, maxWidth: isThisHovered ? 140 : dotSize)
            .background(
                Capsule()
                    .fill(isThisHovered ? color.opacity(0.85) : Color.clear)
                    .overlay(
                        Capsule()
                            .stroke(Color.black.opacity(0.15), lineWidth: 0.5)
                    )
            )
            .clipShape(Capsule())
            .shadow(color: color.opacity(isThisHovered ? 0.3 : 0), radius: isThisHovered ? 4 : 0)
        }
        .buttonStyle(.plain)
        .disabled(isRevived)
        .opacity(isRevived ? 0.4 : (isAnyHovered && !isThisHovered ? 0.3 : 1.0))
        .zIndex(isThisHovered ? 1 : 0)
        .onHover { hovering in
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                isHovering = hovering
                hoveredButton = hovering ? index : nil
            }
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
    let screenshotPath: String?
    let supermemoryId: String?
    let sourceType: String?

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

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var fragment: IdeaFragment?
    @State private var isEditing = false
    @State private var editedDistilled = ""
    @State private var editedRationale = ""
    @State private var editedThoughtType: ThoughtType = .spark
    @State private var isSaving = false
    @State private var saveError: String?
    @State private var showSuccess = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(isEditing ? "Edit Fragment" : "Fragment Detail")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                if fragment != nil && isEditing {
                    Button("Cancel") { cancelEdit() }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                }
                Button(isEditing ? "Save" : "Edit") {
                    if isEditing { saveChanges() } else { startEditing() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isSaving)
                Button("Close") { dismiss() }
                    .buttonStyle(.plain)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    screenshotPreview

                    if isEditing {
                        editableFields
                    } else {
                        readOnlyFields
                    }

                    metadataFields
                }
            }
        }
        .padding()
        .frame(width: 480, height: 580)
        .overlay(alignment: .top) {
            if showSuccess {
                Text("Changes saved")
                    .font(.body)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .shadow(radius: 4)
                    .padding(.top, 10)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .task {
            fragment = fetchFragment()
        }
    }

    private func fetchFragment() -> IdeaFragment? {
        let targetId = echo.fragmentId
        let descriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.id == targetId }
        )
        return try? modelContext.fetch(descriptor).first
    }

    // MARK: - Screenshot Preview

    @ViewBuilder
    private var screenshotPreview: some View {
        if let path = echo.screenshotPath ?? fragment?.screenshotPath,
           let image = NSImage(contentsOfFile: path) {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: 200)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3), lineWidth: 1))
        }
    }

    // MARK: - Editable Fields

    private var editableFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Distilled Idea Fragment")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextEditor(text: $editedDistilled)
                    .font(.body)
                    .frame(minHeight: 50)
                    .padding(6)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3), lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Capture Rationale")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextEditor(text: $editedRationale)
                    .font(.body)
                    .frame(minHeight: 50)
                    .padding(6)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3), lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Thought Type")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("", selection: $editedThoughtType) {
                    ForEach(ThoughtType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    // MARK: - Read-Only Fields

    private var readOnlyFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            fieldRow("Distilled Fragment", echo.title)
            fieldRow("Rationale", echo.rationale)
            fieldRow("Thought Type", echo.thoughtType)
            fieldRow("Confidence", echo.confidenceLabel.rawValue)
            fieldRow("Score", String(format: "%.2f", echo.confidenceScore))
        }
    }

    private var metadataFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            if let title = echo.sourceTitle { metaRow("Source Title", title) }
            if let url = echo.sourceURL { metaRow("Source URL", url) }
            if let text = echo.sourceText { metaRow("Source Text", text) }
            if let smId = echo.supermemoryId { metaRow("Supermemory ID", smId) }
            if let fragment {
                metaRow("Created", fragment.createdAt.formatted(date: .abbreviated, time: .shortened))
                metaRow("Status", fragment.status)
                metaRow("Sync", fragment.syncState)
            }
        }
    }

    private func fieldRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body)
                .textSelection(.enabled)
        }
    }

    private func metaRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 100, alignment: .leading)
            Text(value)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .textSelection(.enabled)
        }
    }

    // MARK: - Actions

    private func startEditing() {
        editedDistilled = fragment?.distilledIdeaFragment ?? echo.title
        editedRationale = fragment?.captureRationale ?? echo.rationale
        editedThoughtType = ThoughtType(rawValue: fragment?.thoughtType ?? echo.thoughtType) ?? .spark
        withAnimation { isEditing = true }
    }

    private func cancelEdit() {
        withAnimation { isEditing = false }
    }

    private func saveChanges() {
        guard let fragment else { return }
        isSaving = true
        saveError = nil

        fragment.distilledIdeaFragment = editedDistilled.trimmingCharacters(in: .whitespacesAndNewlines)
        fragment.captureRationale = editedRationale.trimmingCharacters(in: .whitespacesAndNewlines)
        fragment.thoughtType = editedThoughtType.rawValue
        fragment.updatedAt = Date()
        fragment.syncState = SyncState.pendingSync.rawValue

        try? modelContext.save()

        Task {
            await resyncFragment(fragment)
            await MainActor.run {
                isSaving = false
                isEditing = false
                showSuccessToast()
            }
        }
    }

    private func resyncFragment(_ fragment: IdeaFragment) async {
        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        if let smId = fragment.supermemoryId {
            _ = try? await client.deleteDocument(id: smId)
        }

        do {
            let content = "\(fragment.distilledIdeaFragment)\n\(fragment.captureRationale)\n\(fragment.sourceText ?? "")"
            let metadata: [String: String] = [
                "kind": "idea_fragment",
                "fragment_id": fragment.id.uuidString,
                "thought_type": fragment.thoughtType,
                "status": "available",
                "created_at": ISO8601DateFormatter().string(from: fragment.createdAt),
            ]
            let containerTag = "afterthought"
            let response = try await client.addDocument(
                content: content,
                containerTag: containerTag,
                customId: fragment.id.uuidString,
                metadata: metadata
            )
            fragment.supermemoryId = response.id
            fragment.syncState = SyncState.synced.rawValue
        } catch {
            fragment.syncState = SyncState.syncFailed.rawValue
        }

        try? modelContext.save()
    }

    private func showSuccessToast() {
        showSuccess = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showSuccess = false }
        }
    }
}
