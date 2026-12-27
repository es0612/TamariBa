import SwiftData
import SwiftUI

/// 最初に開いたときの案内。部屋の図を保存すると、次からは出ない。
struct WelcomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isEditing = false
    @State private var isSaveFailed = false

    private let room = Room.template

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("いつも物がたまる場所を、見つける")
                    .font(.system(.title, design: .rounded).bold())
                    .accessibilityAddTraits(.isHeader)
                Text("寝る前に、床に残った物の場所へ印をつける。何晩か重ねると、同じ場所が見えてくる。")
                    .font(.system(.body, design: .rounded))
                RoomCanvas(room: room)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                Text("まず、この図を自分の部屋に近づける。だいたいでよくて、あとからでも直せる。")
                    .font(.system(.body, design: .rounded))
            }
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FloorActions(
                primary: "自分の部屋に近づける", onPrimary: { isEditing = true },
                secondary: "このまま始める", onSecondary: start
            )
        }
        .foregroundStyle(Color.ink)
        .background(Color.ground, ignoresSafeAreaEdges: .all)
        .fullScreenCover(isPresented: $isEditing) {
            RoomEditorView(furniture: room.furniture, hasNights: false)
        }
        .alert("保存できなかった", isPresented: $isSaveFailed) {
            Button("閉じる") {}
        } message: {
            Text("もう一度「このまま始める」を押してください。")
        }
    }

    private func start() {
        do {
            try modelContext.saveRoom(room.furniture)
        } catch {
            isSaveFailed = true
        }
    }
}
