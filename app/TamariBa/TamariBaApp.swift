import SwiftData
import SwiftUI

@main
struct TamariBaApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [NightRecord.self, RoomRecord.self, TrialRecord.self])
    }
}
