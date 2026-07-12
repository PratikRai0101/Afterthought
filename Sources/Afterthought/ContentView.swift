import SwiftUI
import SwiftData
import AfterthoughtCore

extension Notification.Name {
    static let afterthoughtShowFastCapture = Notification.Name("afterthoughtShowFastCapture")
    static let afterthoughtShowSettings = Notification.Name("afterthoughtShowSettings")
}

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
        .onReceive(NotificationCenter.default.publisher(for: .afterthoughtShowFastCapture)) { _ in
            showFastCapture = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .afterthoughtShowSettings)) { _ in
            showSettings = true
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.08))
                    .frame(width: 96, height: 96)
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.accentColor.opacity(0.6))
            }
            .padding(.bottom, 8)

            Text("Afterthought")
                .font(.title)
                .fontWeight(.semibold)
            Text("Select a project or open Inbox to get started")
                .foregroundStyle(.secondary)
            Text("Press \u{2318}N to capture your first thought")
                .font(.callout)
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
