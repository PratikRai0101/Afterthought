import SwiftUI
import SwiftData
import AfterthoughtCore

struct InboxView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var showFastCapture = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Inbox", systemImage: "tray")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Spacer()
                Button(action: { showFastCapture = true }) {
                    Label("Capture", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, 32)
            .padding(.top, 32)

            fragmentList
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $showFastCapture) {
            FastCaptureView(project: nil)
        }
    }

    @ViewBuilder
    private var fragmentList: some View {
        let fragments = fetchInboxFragments()

        if fragments.isEmpty {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.08))
                        .frame(width: 80, height: 80)
                    Image(systemName: "tray")
                        .font(.system(size: 44))
                        .foregroundStyle(Color.accentColor.opacity(0.6))
                }
                .padding(.bottom, 8)

                Text("Inbox is empty")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Text("Capture thoughts, links, and screenshots. They'll appear here.")
                    .font(.callout)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List {
                ForEach(fragments) { fragment in
                    FragmentRowView(fragment: fragment)
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        let fragment = fragments[index]
                        fragment.status = FragmentStatus.deleted.rawValue
                    }
                    try? modelContext.save()
                }
            }
            .listStyle(.plain)
        }
    }

    private func fetchInboxFragments() -> [IdeaFragment] {
        let descriptor = FetchDescriptor<IdeaFragment>(
            predicate: #Predicate { $0.project == nil && $0.status == "Available" },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }
}

struct FragmentRowView: View {
    let fragment: IdeaFragment

    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 12) {
            screenshotThumbnail

            VStack(alignment: .leading, spacing: 4) {
                Text(fragment.distilledIdeaFragment)
                    .font(.body)
                    .fontWeight(.medium)
                Text(fragment.captureRationale)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            HStack(spacing: 8) {
                syncIndicator
                Text(fragment.thoughtType)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isHovering ? Color(nsColor: .controlBackgroundColor) : Color.clear)
        )
        .animation(.easeOut(duration: 0.1), value: isHovering)
        .onHover { hovering in
            isHovering = hovering
        }
    }

    @ViewBuilder
    private var screenshotThumbnail: some View {
        if let path = fragment.screenshotPath, let image = NSImage(contentsOfFile: path) {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.secondary.opacity(0.2), lineWidth: 1))
        }
    }

    @ViewBuilder
    private var syncIndicator: some View {
        if fragment.syncState == SyncState.synced.rawValue {
            Image(systemName: "icloud")
                .foregroundStyle(.blue)
                .font(.caption)
        } else if fragment.syncState == SyncState.pendingSync.rawValue {
            Image(systemName: "icloud.slash")
                .foregroundStyle(.orange)
                .font(.caption)
        } else if fragment.syncState == SyncState.syncFailed.rawValue {
            Image(systemName: "exclamationmark.icloud")
                .foregroundStyle(.red)
                .font(.caption)
        }
    }
}
