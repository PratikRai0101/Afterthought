public enum SyncState: String, Codable, Sendable {
    case pendingSync = "Pending Sync"
    case synced = "Synced"
    case syncFailed = "Sync Failed"
}
