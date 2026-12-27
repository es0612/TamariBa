import SwiftData
import SwiftUI

struct ContentView: View {
    @Query private var rooms: [RoomRecord]
    @Query private var nights: [NightRecord]

    var body: some View {
        Group {
            if let room = rooms.first {
                MainView(room: Room(furniture: room.furniture), nights: nights.compactMap(\.night))
            } else {
                WelcomeView()
            }
        }
        .tint(.controlAccent)
    }
}

private struct MainView: View {
    private enum Screen: Hashable {
        case floor
        case piles
    }

    let room: Room
    let nights: [Night]

    @State private var screen = Screen.floor
    @State private var isEditingRoom = false

    var body: some View {
        TabView(selection: $screen) {
            FloorView(room: room, nights: nights) {
                isEditingRoom = true
            } onShowPiles: {
                screen = .piles
            }
            .tabItem { Label("今夜の床", systemImage: "moon.fill") }
            .tag(Screen.floor)
            PileMapView(room: room, nights: nights) { isEditingRoom = true }
                .tabItem { Label("たまり場", systemImage: "square.stack.3d.up.fill") }
                .tag(Screen.piles)
        }
        .fullScreenCover(isPresented: $isEditingRoom) {
            RoomEditorView(furniture: room.furniture, hasNights: !nights.isEmpty)
        }
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: [NightRecord.self, RoomRecord.self], inMemory: true)
}
#endif
