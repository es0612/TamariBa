import SwiftData
import SwiftUI

struct ContentView: View {
    private enum Screen: Hashable {
        case floor
        case piles
    }

    @Query private var records: [NightRecord]
    @State private var tab = Screen.floor

    private let room = Room.sample

    var body: some View {
        let nights = records.compactMap(\.night)
        TabView(selection: $tab) {
            FloorView(room: room, nights: nights) { tab = .piles }
                .tabItem { Label("今夜の床", systemImage: "moon.fill") }
                .tag(Screen.floor)
            PileMapView(room: room, nights: nights)
                .tabItem { Label("たまり場", systemImage: "square.stack.3d.up.fill") }
                .tag(Screen.piles)
        }
        .tint(.controlAccent)
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: NightRecord.self, inMemory: true)
}
#endif
