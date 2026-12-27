import SwiftData
import SwiftUI

struct ContentView: View {
    @Query private var rooms: [RoomRecord]
    @Query private var nights: [NightRecord]
    @Query private var trials: [TrialRecord]

    var body: some View {
        Group {
            if let room = rooms.first {
                MainView(room: Room(furniture: room.furniture), nights: nights.compactMap(\.night), trials: trials)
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
        case trial
    }

    let room: Room
    let nights: [Night]
    let trials: [TrialRecord]

    @Environment(\.modelContext) private var modelContext
    @State private var screen = Screen.floor
    @State private var isEditingRoom = false
    /// 置き方を変える場所。選んでいる間だけある。
    @State private var changingSpot: Spot?
    @State private var isSaveFailed = false

    var body: some View {
        TabView(selection: $screen) {
            FloorView(room: room, nights: nights) {
                isEditingRoom = true
            } onShowPiles: {
                screen = .piles
            }
            .tabItem { Label("今夜の床", systemImage: "moon.fill") }
            .tag(Screen.floor)
            PileMapView(
                room: room, nights: nights, keptFixes: trials.keptFixes, hasTrial: trials.active != nil,
                onEditRoom: { isEditingRoom = true },
                onChange: { changingSpot = $0 },
                onShowTrial: { screen = .trial }
            )
            .tabItem { Label("たまり場", systemImage: "square.stack.3d.up.fill") }
            .tag(Screen.piles)
            trialScreen
                .tabItem { Label("ためす", systemImage: "arrow.left.arrow.right") }
                .tag(Screen.trial)
        }
        .fullScreenCover(item: $changingSpot) { spot in
            FixPickerView(spot: spot, room: room, nights: nights) { screen = .trial }
        }
        .alert("保存できなかった", isPresented: $isSaveFailed) {
            Button("閉じる") {}
        } message: {
            Text("もう一度押してください。")
        }
        .fullScreenCover(isPresented: $isEditingRoom) {
            RoomEditorView(furniture: room.furniture, hasNights: !nights.isEmpty, hasTrial: trials.active != nil)
        }
    }

    @ViewBuilder
    private var trialScreen: some View {
        if let record = trials.active, let trial = record.trial {
            TrialView(trial: trial, nights: nights) { ending in
                end(record, as: ending)
            } onRetry: {
                if end(record, as: .reverted) {
                    // 図を直してその場所が無くなっていたら、たまり場から選び直す。
                    changingSpot = room.spots.first { $0.id == trial.spotID }
                    if changingSpot == nil { screen = .piles }
                }
            }
        } else {
            NoTrialView { screen = .piles }
        }
    }

    @discardableResult
    private func end(_ record: TrialRecord, as ending: TrialRecord.Ending) -> Bool {
        do {
            try modelContext.end(record, as: ending)
            if ending == .kept { screen = .piles }
            return true
        } catch {
            isSaveFailed = true
            return false
        }
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: [NightRecord.self, RoomRecord.self, TrialRecord.self], inMemory: true)
}
#endif
