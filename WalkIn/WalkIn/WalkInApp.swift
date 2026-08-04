import SwiftUI
import SwiftData

@main
struct WalkInApp: App {
    @State private var appState = AppState()

    /// On-device only cache. Health data is never written to iCloud/CloudKit
    /// (Apple rule, README §8), so this container stays local.
    private let modelContainer: ModelContainer = {
        let schema = Schema(PersistenceSchema.models)
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: config)
        } catch {
            // Fall back to an in-memory store so the app still launches.
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return try! ModelContainer(for: schema, configurations: fallback)
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .preferredColorScheme(.dark)
                .tint(Palette.electricBlue)
        }
        .modelContainer(modelContainer)
    }
}
