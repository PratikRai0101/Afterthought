import SwiftUI
import SwiftData
import AfterthoughtCore

@main
struct AfterthoughtApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: Project.self, IdeaFragment.self, RecoverySession.self, Revival.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        #if os(macOS)
        WindowGroup {
            ContentView()
                .modelContainer(container)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1200, height: 800)
        #else
        WindowGroup {
            ContentView()
                .modelContainer(container)
        }
        #endif
    }
}
