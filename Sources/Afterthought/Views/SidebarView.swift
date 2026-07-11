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

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                inboxButton

                projectsSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)

            Spacer()

            connectionStatus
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
        Button(action: {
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
            .background(showInbox ? Color.accentColor.opacity(0.15) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
        Button(action: {
            selectedProject = project
            showInbox = false
        }) {
            HStack(spacing: 10) {
                Text(project.name)
                    .font(.body)
                    .lineLimit(1)
                Spacer()
                if selectedProject?.id == project.id {
                    Text("*")
                        .font(.body)
                        .fontWeight(.bold)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(selectedProject?.id == project.id ? Color.accentColor : Color.clear)
            .foregroundColor(selectedProject?.id == project.id ? .white : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Delete", role: .destructive) {
                deleteProject(project)
            }
        }
    }

    private var newProjectButton: some View {
        Button(action: { showNewProject = true }) {
            HStack(spacing: 6) {
                Text("+ New Project")
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Connection Status

    private var connectionStatus: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isSupermemoryConnected ? Color.green : Color.red)
                .frame(width: 8, height: 8)
            Text(isSupermemoryConnected ? "Supermemory Connected" : "Supermemory Offline")
                .font(.caption)
                .foregroundStyle(.secondary)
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
