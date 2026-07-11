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
        List(selection: $selectedProject) {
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
                    .tag(project as Project?)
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
                Button(action: { showNewProject = true }) {
                    Label("New Project", systemImage: "plus")
                }
                .buttonStyle(.plain)
                .popover(isPresented: $showNewProject, arrowEdge: .trailing) {
                    VStack(spacing: 16) {
                        Text("New Project")
                            .font(.headline)
                        TextField("Project Name", text: $newProjectName)
                            .textFieldStyle(.roundedBorder)
                        TextField("Description (optional)", text: $newProjectDescription)
                            .textFieldStyle(.roundedBorder)
                        HStack {
                            Button("Cancel") {
                                showNewProject = false
                                newProjectName = ""
                                newProjectDescription = ""
                            }
                            Button("Create") {
                                createProject()
                            }
                            .disabled(newProjectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    .padding()
                    .frame(width: 320)
                }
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
