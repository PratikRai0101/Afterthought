import SwiftUI
import SwiftData
import AfterthoughtCore

struct SidebarView: View {
    @Binding var selectedProject: Project?
    @Binding var showInbox: Bool
    @Binding var showSettings: Bool

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Project.createdAt, order: .reverse) private var projects: [Project]
    @State private var showNewProject = false
    @State private var newProjectName = ""
    @State private var newProjectDescription = ""
    @State private var isSupermemoryConnected = false
    @State private var hoveredItem: String?
    @State private var isPulsing = false

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                inboxButton

                projectsSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)

            Spacer()

            Divider()

            VStack(spacing: 10) {
                settingsButton

                connectionStatus
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(minWidth: 180, idealWidth: 200)
        .background(Color(nsColor: .windowBackgroundColor))
        .task {
            await checkConnection()
        }
        .sheet(isPresented: $showNewProject) {
            NewProjectView(
                name: $newProjectName,
                description: $newProjectDescription,
                onCreate: createProject,
                onCancel: {
                    showNewProject = false
                    newProjectName = ""
                    newProjectDescription = ""
                }
            )
        }
    }

    // MARK: - Inbox Button

    private var inboxButton: some View {
        let isHovered = hoveredItem == "inbox"
        let isSelected = showInbox

        return Button(action: {
            showInbox = true
            selectedProject = nil
        }) {
            HStack(spacing: 10) {
                Image(systemName: "tray")
                    .font(.body)
                    .frame(width: 20)
                Text("Inbox")
                    .font(.body)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.accentColor : (isHovered ? Color(nsColor: .controlBackgroundColor) : Color.clear))
            )
            .foregroundColor(isSelected ? .white : .primary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.1)) {
                hoveredItem = hovering ? "inbox" : nil
            }
        }
    }

    // MARK: - Projects Section

    private var projectsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(projects) { project in
                projectButton(project)
            }

            newProjectButton
        }
    }

    private func projectButton(_ project: Project) -> some View {
        let isHovered = hoveredItem == project.id.uuidString
        let isSelected = selectedProject?.id == project.id

        return Button(action: {
            selectedProject = project
            showInbox = false
        }) {
            HStack(spacing: 10) {
                Text(project.name)
                    .font(.body)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.accentColor : (isHovered ? Color(nsColor: .controlBackgroundColor) : Color.clear))
            )
            .foregroundColor(isSelected ? .white : .primary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.1)) {
                hoveredItem = hovering ? project.id.uuidString : nil
            }
        }
        .contextMenu {
            Button("Delete", role: .destructive) {
                deleteProject(project)
            }
        }
    }

    private var newProjectButton: some View {
        let isHovered = hoveredItem == "new_project"

        return Button(action: { showNewProject = true }) {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.body)
                Text("New Project")
                    .font(.body)
            }
            .foregroundColor(isHovered ? .primary : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isHovered ? Color.accentColor.opacity(0.6) : Color.secondary.opacity(0.3), lineWidth: 1)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(isHovered ? Color.accentColor.opacity(0.1) : Color.clear)
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.1)) {
                hoveredItem = hovering ? "new_project" : nil
            }
        }
    }

    // MARK: - Settings Button

    private var settingsButton: some View {
        let isHovered = hoveredItem == "settings"

        return Button(action: { showSettings = true }) {
            HStack(spacing: 10) {
                Image(systemName: "gear")
                    .font(.body)
                    .frame(width: 20)
                Text("Settings")
                    .font(.body)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isHovered ? Color(nsColor: .controlBackgroundColor) : Color.clear)
            )
            .foregroundColor(.primary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.1)) {
                hoveredItem = hovering ? "settings" : nil
            }
        }
    }

    // MARK: - Connection Status

    private var connectionStatus: some View {
        HStack(spacing: 8) {
            ZStack {
                if isSupermemoryConnected {
                    Circle()
                        .fill(.green.opacity(0.35))
                        .frame(width: 16, height: 16)
                        .blur(radius: 4)
                        .scaleEffect(isPulsing ? 1.3 : 0.8)
                        .opacity(isPulsing ? 0.6 : 0.2)
                }
                Circle()
                    .fill(isSupermemoryConnected ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
            }
            .frame(width: 20, alignment: .leading)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }

            Text(isSupermemoryConnected ? "Supermemory Connected" : "Supermemory Offline")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    // MARK: - Helpers

    private func deleteProject(_ project: Project) {
        modelContext.delete(project)
        if selectedProject?.id == project.id {
            selectedProject = nil
            showInbox = false
        }
        try? modelContext.save()
    }

    private func createProject() {
        let name = newProjectName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }

        let project = Project(
            name: name,
            description: newProjectDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : newProjectDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        modelContext.insert(project)
        try? modelContext.save()

        selectedProject = project
        showInbox = false
        showNewProject = false
        newProjectName = ""
        newProjectDescription = ""
    }

    private func checkConnection() async {
        let savedURL = UserDefaults.standard.string(forKey: "supermemory_base_url") ?? "http://localhost:6767"
        let savedKey = UserDefaults.standard.string(forKey: "supermemory_api_key") ?? ""
        let client = SupermemoryClient(baseURL: savedURL, apiKey: savedKey)

        do {
            _ = try await client.search(query: "test", containerTag: "afterthought", limit: 1)
            isSupermemoryConnected = true
        } catch {
            isSupermemoryConnected = false
        }
    }
}

// MARK: - New Project Sheet

private struct NewProjectView: View {
    @Binding var name: String
    @Binding var description: String
    let onCreate: () -> Void
    let onCancel: () -> Void

    @FocusState private var nameFieldFocused: Bool

    var body: some View {
        VStack(spacing: 16) {
            Text("New Project")
                .font(.headline)
            TextField("Project Name", text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($nameFieldFocused)
            TextField("Description (optional)", text: $description)
                .textFieldStyle(.roundedBorder)
            HStack {
                Button("Cancel", action: onCancel)
                Button("Create", action: onCreate)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding()
        .frame(width: 320)
        .onAppear {
            nameFieldFocused = true
        }
    }
}
