import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import AfterthoughtCore

struct FastCaptureView: View {
    let project: Project?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var capturedMaterial = ""
    @State private var captureRationale = ""
    @State private var distilledFragment = ""
    @State private var thoughtType: ThoughtType = .spark
    @State private var pendingScreenshotData: Data?
    @State private var capturedURL: String?
    @State private var showValidationError = false
    @State private var validationMessage = ""

    private let captureService = CaptureService()

    var body: some View {
        VStack(spacing: 20) {
            Text("Fast Capture")
                .font(.largeTitle)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)

            materialDropZone

            VStack(alignment: .leading, spacing: 8) {
                Text("Why is this worth remembering?")
                    .font(.headline)
                TextField("e.g. This connects to retrivel architecture im designing", text: $captureRationale)
                    .textFieldStyle(.roundedBorder)
                if showValidationError {
                    Text(validationMessage)
                        .font(.callout)
                        .foregroundStyle(.orange)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Distilled Idea Fragment")
                    .font(.headline)
                TextField("Auto-filled from your rationale...", text: $distilledFragment)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Thought Type")
                    .font(.headline)
                thoughtTypeSelector
            }

            Spacer()

            Button(action: saveCapture) {
                Text("Save To Afterthought")
                    .font(.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut(.return, modifiers: [.command])
            .tint(.accentColor)
            .disabled(capturedMaterial.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(24)
        .frame(width: 480, height: 560)
        .onChange(of: capturedMaterial) { _, newValue in
            autoFillDistilled()
        }
        .onChange(of: captureRationale) { _, newValue in
            autoFillDistilled()
        }
        .onExitCommand {
            dismiss()
        }
    }

    // MARK: - Material Drop Zone

    private var materialDropZone: some View {
        VStack(spacing: 8) {
            if let pendingScreenshotData, let image = NSImage(data: pendingScreenshotData) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, minHeight: 120, maxHeight: 160)
                    .clipped()
            } else if capturedMaterial.isEmpty {
                Text("Drop a screenshot, paste a link or write a thought......")
                    .font(.title3)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
            } else {
                Text(capturedMaterial)
                    .font(.body)
                    .lineLimit(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    capturedMaterial.isEmpty ? Color.secondary.opacity(0.3) : Color.accentColor,
                    style: StrokeStyle(lineWidth: 2, dash: [8, 4])
                )
        )
        .onDrop(of: [.text, .url, .image, .fileURL], isTargeted: nil) { providers in
            handleDrop(providers: providers)
        }
        .onTapGesture {
            if capturedMaterial.isEmpty {
                pasteFromClipboard()
            }
        }
    }

    // MARK: - Thought Type Selector

    private var thoughtTypeSelector: some View {
        HStack(spacing: 0) {
            ForEach(ThoughtType.allCases, id: \.self) { type in
                Button(action: { thoughtType = type }) {
                    Text(type.rawValue)
                        .font(.body)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(thoughtType == type ? Color.accentColor : Color(nsColor: .controlBackgroundColor))
                        .foregroundColor(thoughtType == type ? .white : .primary)
                }
                .buttonStyle(.plain)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Helpers

    private func autoFillDistilled() {
        let material = capturedMaterial.trimmingCharacters(in: .whitespacesAndNewlines)
        let rationale = captureRationale.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !material.isEmpty, !rationale.isEmpty else { return }
        distilledFragment = captureService.autoFillDistilledFragment(
            capturedMaterial: material,
            captureRationale: rationale,
            sourceTitle: nil
        )
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.image.identifier) { item, _ in
                if let data = item as? Data, NSImage(data: data) != nil {
                    DispatchQueue.main.async {
                        self.pendingScreenshotData = data
                        self.capturedURL = nil
                        self.capturedMaterial = "[Screenshot captured]"
                    }
                } else if let url = item as? URL, let data = try? Data(contentsOf: url), NSImage(data: data) != nil {
                    DispatchQueue.main.async {
                        self.pendingScreenshotData = data
                        self.capturedURL = nil
                        self.capturedMaterial = "[Screenshot captured]"
                    }
                } else if let image = item as? NSImage, let tiff = image.tiffRepresentation,
                          let bitmap = NSBitmapImageRep(data: tiff),
                          let data = bitmap.representation(using: .png, properties: [:]) {
                    DispatchQueue.main.async {
                        self.pendingScreenshotData = data
                        self.capturedURL = nil
                        self.capturedMaterial = "[Screenshot captured]"
                    }
                }
            }
            return true
        }

        if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) ||
           provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.url.identifier) { item, _ in
                if let url = item as? URL {
                    DispatchQueue.main.async {
                        self.pendingScreenshotData = nil
                        self.capturedURL = url.absoluteString
                        self.capturedMaterial = url.absoluteString
                    }
                }
            }
            return true
        }

        if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.plainText.identifier) { item, _ in
                if let text = item as? String {
                    DispatchQueue.main.async {
                        self.pendingScreenshotData = nil
                        self.capturedURL = URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines))?.absoluteString
                        self.capturedMaterial = text
                    }
                }
            }
            return true
        }

        return false
    }

    private func pasteFromClipboard() {
        if let image = NSPasteboard.general.readObjects(forClasses: [NSImage.self])?.first as? NSImage,
           let tiff = image.tiffRepresentation,
           let bitmap = NSBitmapImageRep(data: tiff),
           let data = bitmap.representation(using: .png, properties: [:]) {
            pendingScreenshotData = data
            capturedURL = nil
            capturedMaterial = "[Screenshot captured]"
        } else if let string = NSPasteboard.general.string(forType: .string) {
            pendingScreenshotData = nil
            capturedURL = URL(string: string.trimmingCharacters(in: .whitespacesAndNewlines))?.absoluteString
            capturedMaterial = string
        }
    }

    private func sourceTypeForCapture(material: String, sourceURL: String?) -> SourceType {
        if pendingScreenshotData != nil { return .screenshot }
        guard let sourceURL else { return .text }
        return isYouTubeURL(sourceURL) ? .video : .url
    }

    private func isYouTubeURL(_ value: String) -> Bool {
        guard let host = URL(string: value)?.host?.lowercased() else { return false }
        return host == "youtu.be" || host == "youtube.com" || host.hasSuffix(".youtube.com")
    }

    private func saveScreenshotIfNeeded() -> String? {
        guard let pendingScreenshotData else { return nil }
        do {
            let support = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let directory = support.appendingPathComponent("Afterthought/Screenshots", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let url = directory.appendingPathComponent("\(UUID().uuidString).png")
            try pendingScreenshotData.write(to: url, options: .atomic)
            return url.path
        } catch {
            return nil
        }
    }

    private func saveCapture() {
        let material = capturedMaterial.trimmingCharacters(in: .whitespacesAndNewlines)
        let rationale = captureRationale.trimmingCharacters(in: .whitespacesAndNewlines)
        let distilled = distilledFragment.trimmingCharacters(in: .whitespacesAndNewlines)

        let validation = captureService.validateRationale(rationale)
        guard case .valid = validation else {
            showValidationError = true
            if case let .invalid(message) = validation {
                validationMessage = message
            }
            return
        }

        showValidationError = false

        let finalDistilled = distilled.isEmpty ? captureService.autoFillDistilledFragment(
            capturedMaterial: material,
            captureRationale: rationale,
            sourceTitle: nil
        ) : distilled
        let sourceURL = capturedURL ?? URL(string: material)?.absoluteString
        let sourceType = sourceTypeForCapture(material: material, sourceURL: sourceURL)

        let fragment = IdeaFragment(
            distilledIdeaFragment: finalDistilled,
            captureRationale: rationale,
            sourceText: material,
            sourceTitle: nil,
            sourceURL: sourceURL,
            screenshotPath: saveScreenshotIfNeeded(),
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
            let containerTag = "afterthought"

            let metadata: [String: String] = [
                "kind": "idea_fragment",
                "fragment_id": fragment.id.uuidString,
                "project_id": projectId,
                "project_name": projectName,
                "thought_type": fragment.thoughtType,
                "source_type": fragment.sourceType,
                "source_url": fragment.sourceURL ?? "",
                "screenshot_path": fragment.screenshotPath ?? "",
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
