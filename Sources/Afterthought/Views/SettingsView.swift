import SwiftUI
import SwiftData
import AfterthoughtCore

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var baseURL: String = "http://localhost:6767"
    @State private var apiKey: String = ""
    @State private var connectionStatus: ConnectionStatus = .unknown
    @State private var pendingSyncCount = 0
    @State private var failedSyncCount = 0
    @State private var isLoadingDemo = false
    @State private var isClearingDemo = false
    @State private var demoFeedback: String?
    @State private var demoFeedbackIsError = false

    enum ConnectionStatus: String {
        case connected = "Connected"
        case disconnected = "Disconnected"
        case unknown = "Unknown"
    }

    var body: some View {
        TabView {
            connectionTab
                .tabItem { Label("Connection", systemImage: "antenna.radiowaves.left.and.right") }

            dataTab
                .tabItem { Label("Data", systemImage: "externaldrive") }

            aboutTab
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 480, height: 360)
        .task {
            await checkConnection()
            loadSyncCounts()
        }
    }

    private var connectionTab: some View {
        Form {
            Section("Supermemory Local") {
                HStack {
                    TextField("Base URL", text: $baseURL)
                        .textFieldStyle(.roundedBorder)
                    Button("Save") {
                        UserDefaults.standard.set(baseURL, forKey: "supermemory_base_url")
                        UserDefaults.standard.set(apiKey, forKey: "supermemory_api_key")
                    }
                }

                HStack {
                    statusIndicator
                    Text(connectionStatus.rawValue)
                        .foregroundStyle(connectionStatus == .connected ? .green : .secondary)
                    Spacer()
                    Button("Check Again") {
                        Task { await checkConnection() }
                    }
                    .buttonStyle(.borderless)
                }
            }

            Section("Sync Status") {
                HStack {
                    Text("Pending Sync")
                    Spacer()
                    Text("\(pendingSyncCount)")
                        .foregroundStyle(pendingSyncCount > 0 ? .orange : .secondary)
                }
                HStack {
                    Text("Failed Sync")
                    Spacer()
                    Text("\(failedSyncCount)")
                        .foregroundStyle(failedSyncCount > 0 ? .red : .secondary)
                }
                if pendingSyncCount > 0 || failedSyncCount > 0 {
                    Button("Retry All") {
                        Task { await retrySync() }
                    }
                }
            }
        }
        .padding()
    }

    private var dataTab: some View {
        Form {
            Section("Demo Data") {
                Text("Load demo fragments and sessions for the hackathon demo.")
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    if isLoadingDemo {
                        ProgressView()
                            .controlSize(.small)
                    }
                    Button("Load Demo Memories") {
                        Task { await loadDemoMemories() }
                    }
                    .disabled(isLoadingDemo || isClearingDemo)

                    if isClearingDemo {
                        ProgressView()
                            .controlSize(.small)
                    }
                    Button("Clear Demo Memories") {
                        Task { await clearDemoMemories() }
                    }
                    .disabled(isLoadingDemo || isClearingDemo)
                }

                if let feedback = demoFeedback {
                    Text(feedback)
                        .font(.caption)
                        .foregroundStyle(demoFeedbackIsError ? .red : .green)
                        .transition(.opacity)
                }
            }

            Section("Local Storage") {
                Text("All your fragments, screenshots, and recovery history stay on this Mac. Search runs through Supermemory Local at the configured URL.")
                    .foregroundStyle(.secondary)
                Text("No cloud accounts required. No external LLM calls needed.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .animation(.easeOut(duration: 0.2), value: demoFeedback)
    }

    private var aboutTab: some View {
        Form {
            Text("Afterthought")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Version 1.0.0")
                .foregroundStyle(.secondary)
            Text("Your unfinished ideas, revived when they matter.")
                .foregroundStyle(.secondary)
                .padding(.top, 4)
        }
        .padding()
    }

    private var statusIndicator: some View {
        Circle()
            .fill(connectionStatus == .connected ? Color.green : connectionStatus == .disconnected ? Color.red : Color.gray)
            .frame(width: 10, height: 10)
    }

    private func checkConnection() async {
        connectionStatus = .unknown

        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        baseURL = savedURL
        apiKey = savedKey

        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)
        do {
            let healthy = try await client.checkHealth()
            connectionStatus = healthy ? .connected : .disconnected
        } catch {
            connectionStatus = .disconnected
        }
    }

    private func loadSyncCounts() {
        let pendingDescriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.syncState == "Pending Sync" }
        )
        let failedDescriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.syncState == "Sync Failed" }
        )
        do {
            pendingSyncCount = try modelContext.fetchCount(pendingDescriptor)
            failedSyncCount = try modelContext.fetchCount(failedDescriptor)
        } catch {
            pendingSyncCount = 0
            failedSyncCount = 0
        }
    }

    private func retrySync() async {
        let pendingDescriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.syncState == "Pending Sync" || $0.syncState == "Sync Failed" }
        )
        let pendingItems: [IdeaFragment]
        do {
            pendingItems = try modelContext.fetch(pendingDescriptor)
        } catch {
            return
        }

        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        for item in pendingItems {
            do {
                let containerTag = "user:local"
                let content = [item.distilledIdeaFragment, item.captureRationale, item.sourceText ?? ""]
                    .filter { !$0.isEmpty }
                    .joined(separator: "\n")
                let response = try await client.addDocument(
                    content: content,
                    containerTag: containerTag,
                    customId: item.id.uuidString
                )
                item.supermemoryId = response.id
                item.syncState = SyncState.synced.rawValue
            } catch {
                item.syncState = SyncState.syncFailed.rawValue
            }
        }

        try? modelContext.save()
        loadSyncCounts()
    }

    private func loadDemoMemories() async {
        isLoadingDemo = true
        demoFeedback = nil

        let seedService = DemoSeedService()

        let existingDescriptor = FetchDescriptor<Project>(
            predicate: #Predicate { $0.isDemo == true }
        )
        let existingProjects: [Project]
        do {
            existingProjects = try modelContext.fetch(existingDescriptor)
        } catch {
            existingProjects = []
        }
        if !existingProjects.isEmpty {
            demoFeedback = "Demo data already loaded. Clear it first to reload."
            isLoadingDemo = false
            return
        }

        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        var projectCount = 0
        var fragmentSuccessCount = 0
        var fragmentFailCount = 0
        var sessionCount = 0
        var allDemoFragments: [IdeaFragment] = []

        // 1. Create projects with their fragments
        for seedProject in seedService.projects {
            let project = Project(name: seedProject.name, description: seedProject.description, isDemo: true)
            modelContext.insert(project)
            projectCount += 1

            for seed in seedProject.fragments {
                let fragment = await createDemoFragment(from: seed, project: project, client: client)
                allDemoFragments.append(fragment)
                if fragment.syncState == SyncState.synced.rawValue {
                    fragmentSuccessCount += 1
                } else {
                    fragmentFailCount += 1
                }
            }
        }

        // 2. Create inbox fragments (projectless)
        for seed in seedService.inboxFragments {
            let fragment = await createDemoFragment(from: seed, project: nil, client: client)
            allDemoFragments.append(fragment)
            if fragment.syncState == SyncState.synced.rawValue {
                fragmentSuccessCount += 1
            } else {
                fragmentFailCount += 1
            }
        }

        try? modelContext.save()

        // 3. Build title -> ID lookup for revival mapping
        let fragmentByTitle: [String: UUID] = Dictionary(
            allDemoFragments.map { ($0.distilledIdeaFragment, $0.id) },
            uniquingKeysWith: { first, _ in first }
        )

        // 4. Create demo recovery sessions with revivals
        for seedSession in seedService.sessions {
            let project = seedService.projects.first.flatMap { _ in
                let descriptor = FetchDescriptor<Project>(
                    predicate: #Predicate { $0.isDemo == true }
                )
                return try? modelContext.fetch(descriptor).first
            }

            let session = RecoverySession(currentThought: seedSession.currentThought, project: project)
            session.syncState = SyncState.synced.rawValue
            session.createdAt = Calendar.current.date(byAdding: .day, value: -seedSession.daysAgo, to: Date()) ?? Date()
            modelContext.insert(session)

            for title in seedSession.revivedFragmentTitles {
                if let fragmentId = fragmentByTitle[title] {
                    let revival = Revival(
                        fragmentId: fragmentId,
                        recoverySession: session
                    )
                    revival.createdAt = Calendar.current.date(byAdding: .day, value: -seedSession.daysAgo + 1, to: Date()) ?? Date()
                    modelContext.insert(revival)
                    session.revivals.append(revival)
                }
            }

            sessionCount += 1
        }

        try? modelContext.save()

        // 5. Feedback
        if fragmentFailCount == 0 {
            demoFeedback = "Loaded \(projectCount) projects, \(allDemoFragments.count) fragments, \(sessionCount) sessions."
            demoFeedbackIsError = false
        } else {
            demoFeedback = "Loaded \(fragmentSuccessCount)/\(allDemoFragments.count) memories synced, \(sessionCount) sessions."
            demoFeedbackIsError = true
        }
        isLoadingDemo = false
    }

    private func createDemoFragment(from seed: DemoSeedService.SeedFragment, project: Project?, client: SupermemoryClient) async -> IdeaFragment {
        let fragment = IdeaFragment(
            distilledIdeaFragment: seed.distilledIdeaFragment,
            captureRationale: seed.captureRationale,
            sourceText: seed.sourceText,
            sourceTitle: seed.sourceTitle,
            sourceURL: seed.sourceURL,
            thoughtType: seed.thoughtType,
            sourceType: seed.sourceType,
            project: project,
            isDemo: true
        )
        fragment.createdAt = Calendar.current.date(byAdding: .day, value: -seed.daysAgo, to: Date()) ?? Date()
        fragment.syncState = SyncState.pendingSync.rawValue

        if seed.sourceType == .screenshot {
            fragment.screenshotPath = generatePlaceholderImage(
                title: seed.distilledIdeaFragment,
                isVideo: false
            )
        }

        modelContext.insert(fragment)

        do {
            let metadata: [String: String] = [
                "kind": "idea_fragment",
                "fragment_id": fragment.id.uuidString,
                "project_id": project?.id.uuidString ?? "",
                "project_name": project?.name ?? "",
                "thought_type": seed.thoughtType.rawValue,
                "source_type": seed.sourceType.rawValue,
                "source_url": seed.sourceURL ?? "",
                "screenshot_path": fragment.screenshotPath ?? "",
                "status": "available",
                "demo": "true",
                "created_at": ISO8601DateFormatter().string(from: fragment.createdAt),
            ]
            let containerTag = "afterthought"
            let content = "\(seed.distilledIdeaFragment)\n\(seed.captureRationale)\n\(seed.sourceText)"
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

        return fragment
    }

    private func generatePlaceholderImage(title: String, isVideo: Bool) -> String? {
        let imageSize = NSSize(width: 400, height: 200)
        let backgroundColor: NSColor = isVideo ? NSColor(red: 0.15, green: 0.2, blue: 0.4, alpha: 1.0) : NSColor(red: 0.3, green: 0.15, blue: 0.05, alpha: 1.0)
        let accentColor: NSColor = isVideo ? NSColor(red: 0.3, green: 0.5, blue: 0.9, alpha: 1.0) : NSColor.orange

        let image = NSImage(size: imageSize)
        image.lockFocus()

        backgroundColor.setFill()
        NSRect(origin: .zero, size: imageSize).fill()

        let centerX = imageSize.width / 2
        let centerY = imageSize.height / 2

        if isVideo {
            let playPath = NSBezierPath()
            playPath.move(to: NSPoint(x: centerX - 20, y: centerY - 30))
            playPath.line(to: NSPoint(x: centerX - 20, y: centerY + 30))
            playPath.line(to: NSPoint(x: centerX + 25, y: centerY))
            playPath.close()
            accentColor.withAlphaComponent(0.6).setFill()
            playPath.fill()
        } else {
            let rect = NSRect(x: centerX - 30, y: centerY - 25, width: 60, height: 50)
            let cameraPath = NSBezierPath(roundedRect: rect, xRadius: 6, yRadius: 6)
            accentColor.withAlphaComponent(0.5).setFill()
            cameraPath.fill()
            let lens = NSBezierPath(ovalIn: NSRect(x: centerX - 10, y: centerY - 10, width: 20, height: 20))
            accentColor.withAlphaComponent(0.7).setFill()
            lens.fill()
        }

        let truncatedTitle = title.count > 40 ? String(title.prefix(37)) + "..." : title
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 14, weight: .medium),
            .foregroundColor: NSColor.white.withAlphaComponent(0.9),
        ]
        let titleStr = NSAttributedString(string: truncatedTitle, attributes: attrs)
        let titleSize = titleStr.size()
        titleStr.draw(at: NSPoint(x: centerX - titleSize.width / 2, y: 20))

        let badge = isVideo ? "VIDEO" : "SCREENSHOT"
        let badgeAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 10, weight: .bold),
            .foregroundColor: NSColor.white.withAlphaComponent(0.4),
        ]
        let badgeStr = NSAttributedString(string: badge, attributes: badgeAttrs)
        badgeStr.draw(at: NSPoint(x: centerX - 30, y: imageSize.height - 22))

        image.unlockFocus()

        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            return nil
        }

        do {
            let support = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let directory = support.appendingPathComponent("Afterthought/Screenshots", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let url = directory.appendingPathComponent("demo_\(UUID().uuidString).png")
            try pngData.write(to: url, options: .atomic)
            return url.path
        } catch {
            return nil
        }
    }

    private func clearDemoMemories() async {
        isClearingDemo = true
        demoFeedback = nil

        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        let projectDescriptor = FetchDescriptor<Project>(
            predicate: #Predicate { $0.isDemo == true }
        )
        let demoProjects: [Project]
        do {
            demoProjects = try modelContext.fetch(projectDescriptor)
        } catch {
            demoFeedback = "Error fetching demo data."
            demoFeedbackIsError = true
            isClearingDemo = false
            return
        }

        var clearedCount = 0

        // Collect all fragment supermemory IDs before deletion
        var supermemoryIds: [String] = []
        for project in demoProjects {
            for fragment in project.fragments {
                if let smId = fragment.supermemoryId {
                    supermemoryIds.append(smId)
                }
                clearedCount += 1
            }
        }

        // Also handle inbox demo fragments (projectless)
        let fragmentDescriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.isDemo == true && $0.project == nil }
        )
        if let inboxFragments = try? modelContext.fetch(fragmentDescriptor) {
            for fragment in inboxFragments {
                if let smId = fragment.supermemoryId {
                    supermemoryIds.append(smId)
                }
                modelContext.delete(fragment)
                clearedCount += 1
            }
        }

        // Delete from Supermemory
        for smId in supermemoryIds {
            _ = try? await client.deleteDocument(id: smId)
        }

        // Cascade delete projects (which deletes sessions, revivals, and project fragments)
        for project in demoProjects {
            modelContext.delete(project)
        }

        try? modelContext.save()

        demoFeedback = "Cleared \(clearedCount) demo memories."
        demoFeedbackIsError = false
        isClearingDemo = false
    }
}
