import SwiftUI
import SwiftData
import AfterthoughtCore
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct AfterthoughtApp: App {
    let container: ModelContainer

    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    init() {
        do {
            container = try ModelContainer(for: Project.self, IdeaFragment.self, RecoverySession.self, Revival.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1200, height: 800)
        .commands {
            CommandMenu("Afterthought") {
                Button("Fast Capture") {
                    NotificationCenter.default.post(name: .afterthoughtShowFastCapture, object: nil)
                }
                .keyboardShortcut("n", modifiers: [.command])

                Button("Settings") {
                    NotificationCenter.default.post(name: .afterthoughtShowSettings, object: nil)
                }
                .keyboardShortcut(",", modifiers: [.command])
            }
        }
    }
}
