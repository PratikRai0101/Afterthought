import SwiftUI
import SwiftData
import AfterthoughtCore

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedProject: Project?
    @State private var showInbox = false
    @State private var showSettings = false
    @State private var showFastCapture = false

    var body: some View {
        NavigationSplitView {
            SidebarView(
                selectedProject: $selectedProject,
                showInbox: $showInbox,
                showSettings: $showSettings
            )
        } detail: {
            if showInbox {
                InboxView()
            } else if let project = selectedProject {
                ProjectHomeView(project: project)
            } else {
                emptyStateView
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showFastCapture) {
            FastCaptureView(project: selectedProject)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Afterthought")
                .font(.title)
                .fontWeight(.semibold)
            Text("Select a project or open Inbox to get started")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
