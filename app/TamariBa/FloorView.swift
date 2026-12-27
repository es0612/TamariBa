import SwiftData
import SwiftUI

/// 寝る前に、床に物が残っている所へ印をつけて記録する画面。
struct FloorView: View {
    let room: Room
    let nights: [Night]
    let onShowPiles: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var day = NightDay(containing: .now)
    @State private var draft = NightDraft()
    @State private var isRevising = false
    @State private var isSaveFailed = false

    private var recorded: Night? {
        nights.first { $0.day == day }
    }

    var body: some View {
        Group {
            if let recorded, !isRevising {
                FloorRecordedView(room: room, night: recorded, onShowPiles: onShowPiles) {
                    draft = NightDraft(marks: recorded.marks)
                    isRevising = true
                }
            } else {
                FloorDraftView(
                    room: room, day: day, draft: $draft,
                    onRecord: record,
                    onCancel: isRevising ? startOver : nil
                )
            }
        }
        .onChange(of: scenePhase) {
            // 開いたまま次の夜になっていたら、新しい夜として始める。
            let current = NightDay(containing: .now)
            guard scenePhase == .active, current != day else { return }
            day = current
            startOver()
        }
        .alert("記録できなかった", isPresented: $isSaveFailed) {
            Button("閉じる") {}
        } message: {
            Text("印は残っています。もう一度「記録する」を押してください。")
        }
    }

    private func record() {
        do {
            try modelContext.record(draft.marks, on: day)
            startOver()
        } catch {
            isSaveFailed = true
        }
    }

    private func startOver() {
        draft = NightDraft()
        isRevising = false
    }
}

/// 印をつけている途中。
struct FloorDraftView: View {
    let room: Room
    let day: NightDay
    @Binding var draft: NightDraft
    let onRecord: () -> Void
    /// 記録を直しているときだけある。
    let onCancel: (() -> Void)?

    @State private var kind = ItemKind.toy

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                FloorHeadline(lead: day.label, title: "床に残っている所をさわる", note: note)
                floor
                ItemKindPicker(selection: $kind)
            }
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FloorActions(primary: "この床を記録する", onPrimary: onRecord, secondary: "直すのをやめる", onSecondary: onCancel)
        }
        .foregroundStyle(Color.ink)
        .background(Color.ground, ignoresSafeAreaEdges: .all)
        .sensoryFeedback(.selection, trigger: draft.marks.count)
    }

    private var note: String {
        draft.marks.isEmpty
            ? "何もなければ、そのまま記録する。"
            : "印は\(draft.marks.count)つ。印をさわると消える。"
    }

    private var floor: some View {
        MarkedRoom(room: room, marks: draft.marks)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / room.width
                    Color.clear
                        .contentShape(.rect)
                        .onTapGesture { location in
                            draft.touch(RoomPoint(x: location.x / scale, y: location.y / scale), kind: kind, in: room)
                        }
                }
            }
            // 図の位置をねらえなくても、場所の名前を選んで印をつけられるようにする。
            .accessibilityRepresentation {
                VStack {
                    ForEach(room.spots) { spot in
                        let kinds = draft.kinds(at: spot, in: room)
                        Button(spot.name) { draft.toggle(spot, kind: kind, in: room) }
                            .accessibilityValue(kinds.isEmpty ? "印なし" : kinds.map(\.label).joined(separator: "、"))
                            .accessibilityHint(kinds.isEmpty ? "\(kind.label)の印をつけます" : "印を消します")
                    }
                }
            }
    }
}

/// 記録したあと。片付けは促さない。
struct FloorRecordedView: View {
    let room: Room
    let night: Night
    let onShowPiles: () -> Void
    let onRevise: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                FloorHeadline(
                    lead: night.day.label,
                    title: night.summary(in: room),
                    note: "記録した。片付けは、しても、しなくてもいい。"
                )
                MarkedRoom(room: room, marks: night.marks)
            }
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FloorActions(primary: "たまり場を見る", onPrimary: onShowPiles, secondary: "記録を直す", onSecondary: onRevise)
        }
        .foregroundStyle(Color.ink)
        .background(Color.ground, ignoresSafeAreaEdges: .all)
    }
}

private struct FloorHeadline: View {
    let lead: String
    let title: String
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(lead)
                .font(.system(.headline, design: .rounded))
            Text(title)
                .font(.system(.title, design: .rounded).bold())
            Text(note)
                .font(.system(.subheadline, design: .rounded))
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// 部屋の図に、残った物の印を重ねたもの。
private struct MarkedRoom: View {
    let room: Room
    let marks: [Mark]

    var body: some View {
        RoomCanvas(room: room)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / room.width
                    let diameter = NightDraft.markRadius * 2 * scale
                    ForEach(marks.indices, id: \.self) { index in
                        ItemIcon(kind: marks[index].kind)
                            .overlay { Circle().stroke(Color.pile, lineWidth: 3) }
                            .frame(width: diameter, height: diameter)
                            .position(x: marks[index].point.x * scale, y: marks[index].point.y * scale)
                    }
                }
            }
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
    }
}

private struct ItemKindPicker: View {
    @Binding var selection: ItemKind
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columns = dynamicTypeSize.isAccessibilitySize ? 2 : 4
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: columns), spacing: 8) {
            ForEach(ItemKind.allCases, id: \.self) { kind in
                let isSelected = kind == selection
                Button { selection = kind } label: {
                    VStack(spacing: 4) {
                        ItemIcon(kind: kind)
                            .frame(width: 38, height: 38)
                        Text(kind.label)
                            .font(.system(.footnote, design: .rounded).weight(isSelected ? .heavy : .medium))
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(Color.card, in: .rect(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(isSelected ? Color.controlAccent : .clearNight, lineWidth: isSelected ? 3 : 1)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("残っている物")
    }
}

/// 画面の下に、いつも見えているボタン。
private struct FloorActions: View {
    let primary: String
    let onPrimary: () -> Void
    let secondary: String
    let onSecondary: (() -> Void)?

    var body: some View {
        VStack(spacing: 4) {
            Button(action: onPrimary) {
                Text(primary)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(Color.action, in: .rect(cornerRadius: 14))
                    .contentShape(.rect)
            }
            if let onSecondary {
                Button(action: onSecondary) {
                    Text(secondary)
                        .foregroundStyle(Color.controlAccent)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(.rect)
                }
            }
        }
        .buttonStyle(.plain)
        .font(.system(.headline, design: .rounded))
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.ground)
    }
}

#if DEBUG
#Preview("つけている途中") {
    @Previewable @State var draft = NightDraft()
    FloorDraftView(
        room: .sample, day: NightDay(year: 2026, month: 12, day: 27), draft: $draft, onRecord: {}, onCancel: nil
    )
}

#Preview("記録したあと") {
    FloorRecordedView(room: .sample, night: [Night].sample[0], onShowPiles: {}, onRevise: {})
}
#endif
