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
        let demoName = "Supermemory Hackathon Demo"

        let existingDescriptor = FetchDescriptor<Project>(
            predicate: #Predicate { $0.name == demoName }
        )
        let existingProjects: [Project]
        do {
            existingProjects = try modelContext.fetch(existingDescriptor)
        } catch {
            existingProjects = []
        }
        if !existingProjects.isEmpty {
            demoFeedback = "Demo project already loaded."
            isLoadingDemo = false
            return
        }

        let project = Project(name: demoName, description: "Demo project for hackathon presentation", isDemo: true)
        modelContext.insert(project)

        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        var successCount = 0
        var failCount = 0

        for seed in seedService.fragments {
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
            modelContext.insert(fragment)

            do {
                let metadata: [String: String] = [
                    "kind": "idea_fragment",
                    "fragment_id": fragment.id.uuidString,
                    "project_id": project.id.uuidString,
                    "project_name": project.name,
                    "thought_type": seed.thoughtType.rawValue,
                    "source_type": seed.sourceType.rawValue,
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
                successCount += 1
            } catch {
                fragment.syncState = SyncState.syncFailed.rawValue
                failCount += 1
            }
        }

        try? modelContext.save()

        if failCount == 0 {
            demoFeedback = "Loaded \(successCount) demo memories."
            demoFeedbackIsError = false
        } else {
            demoFeedback = "Loaded \(successCount) memories, \(failCount) failed to sync."
            demoFeedbackIsError = true
        }
        isLoadingDemo = false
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

        for project in demoProjects {
            let fragments = project.fragments
            for fragment in fragments {
                if let smId = fragment.supermemoryId {
                    _ = try? await client.deleteDocument(id: smId)
                }
                modelContext.delete(fragment)
                clearedCount += 1
            }
            modelContext.delete(project)
        }

        try? modelContext.save()

        demoFeedback = "Cleared \(clearedCount) demo memories."
        demoFeedbackIsError = false
        isClearingDemo = false
    }
}
