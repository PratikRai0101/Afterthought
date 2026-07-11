import SwiftUI
import SwiftData
import AfterthoughtCore

struct FastCaptureView: View {
    let project: Project?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var capturedMaterial = ""
    @State private var captureRationale = ""
    @State private var sourceType: SourceType = .text
    @State private var thoughtType: ThoughtType = .spark
    @State private var sourceTitle = ""
    @State private var sourceURL = ""
    @State private var showValidationError = false
    @State private var validationMessage = ""

    private let captureService = CaptureService()

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Fast Capture")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                Button("Cancel") { dismiss() }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("What are you capturing?")
                    .font(.headline)
                TextEditor(text: $capturedMaterial)
                    .font(.body)
                    .frame(minHeight: 80)
                    .padding(8)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                    )

                sourceTypePicker
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Why is this worth remembering?")
                        .font(.headline)
                    Spacer()
                    if !captureRationale.isEmpty {
                        Text("\(captureRationale.count) chars")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                TextEditor(text: $captureRationale)
                    .font(.body)
                    .frame(minHeight: 60)
                    .padding(8)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                    )
                if showValidationError {
                    Text(validationMessage)
                        .font(.callout)
                        .foregroundStyle(.orange)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Label("Optional details", systemImage: "ellipsis.circle")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack {
                    Picker("Type", selection: $thoughtType) {
                        ForEach(ThoughtType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                HStack {
                    TextField("Source title (optional)", text: $sourceTitle)
                        .textFieldStyle(.roundedBorder)
                    TextField("Source URL (optional)", text: $sourceURL)
                        .textFieldStyle(.roundedBorder)
                }
            }

            Spacer()

            HStack {
                if let project = project {
                    Text("Capturing into: \(project.name)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Capturing into: Inbox")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button("Cancel") { dismiss() }
                    .buttonStyle(.bordered)

                Button("Save") {
                    saveCapture()
                }
                .buttonStyle(.borderedProminent)
                .disabled(capturedMaterial.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding()
        .frame(width: 520, height: 520)
    }

    private var sourceTypePicker: some View {
        Picker("Source", selection: $sourceType) {
            ForEach(SourceType.allCases, id: \.self) { type in
                Label(title(for: type), systemImage: icon(for: type)).tag(type)
            }
        }
        .pickerStyle(.palette)
    }

    private func title(for type: SourceType) -> String {
        switch type {
        case .text: return "Text"
        case .screenshot: return "Screenshot"
        case .url: return "URL"
        case .snippet: return "Snippet"
        case .article: return "Article"
        case .social: return "Social"
        case .video: return "Video"
        }
    }

    private func icon(for type: SourceType) -> String {
        switch type {
        case .text: return "text.alignleft"
        case .screenshot: return "camera"
        case .url: return "link"
        case .snippet: return "doc.text"
        case .article: return "newspaper"
        case .social: return "bubble.left.and.bubble.right"
        case .video: return "video"
        }
    }

    private func saveCapture() {
        let material = capturedMaterial.trimmingCharacters(in: .whitespacesAndNewlines)
        let rationale = captureRationale.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = sourceTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let url = sourceURL.trimmingCharacters(in: .whitespacesAndNewlines)

        let validation = captureService.validateRationale(rationale)
        guard case .valid = validation else {
            showValidationError = true
            if case let .invalid(message) = validation {
                validationMessage = message
            }
            return
        }

        showValidationError = false

        let distilled = captureService.autoFillDistilledFragment(
            capturedMaterial: material,
            captureRationale: rationale,
            sourceTitle: title.isEmpty ? nil : title
        )

        let fragment = IdeaFragment(
            distilledIdeaFragment: distilled,
            captureRationale: rationale,
            sourceText: material,
            sourceTitle: title.isEmpty ? nil : title,
            sourceURL: url.isEmpty ? nil : url,
            thoughtType: thoughtType,
            sourceType: sourceType,
            project: project
        )

        modelContext.insert(fragment)

        Task {
            await syncFragment(fragment)
        }

        dismiss()
    }

    private func syncFragment(_ fragment: IdeaFragment) async {
        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        do {
            let projectId = fragment.project?.id.uuidString ?? ""
            let projectName = fragment.project?.name ?? ""
            let containerTags = ["user:local", "afterthought"]
            let containerTag = (containerTags + (fragment.project != nil ? ["project:\(projectId)"] : ["inbox"])).joined(separator: ",")

            let metadata: [String: String] = [
                "kind": "idea_fragment",
                "fragment_id": fragment.id.uuidString,
                "project_id": projectId,
                "project_name": projectName,
                "thought_type": fragment.thoughtType,
                "source_type": fragment.sourceType,
                "status": "available",
                "demo": fragment.isDemo ? "true" : "false",
                "created_at": ISO8601DateFormatter().string(from: fragment.createdAt),
            ]

            let content = "\(fragment.distilledIdeaFragment)\n\(fragment.captureRationale)\n\(fragment.sourceText ?? "")"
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

        await MainActor.run {
            try? modelContext.save()
        }
    }
}
