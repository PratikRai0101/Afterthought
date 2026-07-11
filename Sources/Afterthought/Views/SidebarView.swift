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

    var body: some View {
        List {
            Section("Collections") {
                HStack {
                    Image(systemName: "tray")
                        .foregroundStyle(.secondary)
                        .frame(width: 20)
                    Text("Inbox")
                    Spacer()
                }
                .foregroundStyle(showInbox ? Color.accentColor : .primary)
                .contentShape(Rectangle())
                .onTapGesture {
                    showInbox = true
                    selectedProject = nil
                }
            }

            Section("Projects") {
                ForEach(projects) { project in
                    HStack {
                        Image(systemName: "folder")
                            .foregroundStyle(.secondary)
                            .frame(width: 20)
                        Text(project.name)
                        Spacer()
                    }
                    .foregroundStyle(selectedProject?.id == project.id ? Color.accentColor : .primary)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedProject = project
                        showInbox = false
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        let project = projects[index]
                        modelContext.delete(project)
                        if selectedProject?.id == project.id {
                            selectedProject = nil
                            showInbox = false
                        }
                    }
                    try? modelContext.save()
                }
            }

            Section {
                newProjectButton
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 200)
        .toolbar {
            ToolbarItem {
                Button(action: { showSettings = true }) {
                    Image(systemName: "gearshape")
                }
            }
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

    private var newProjectButton: some View {
        Button(action: { showNewProject = true }) {
            Label("New Project", systemImage: "plus")
        }
        .buttonStyle(.plain)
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
}

// MARK: - Separate sheet view so FocusState works reliably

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
