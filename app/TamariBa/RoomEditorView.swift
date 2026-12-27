import SwiftData
import SwiftUI

/// 家具を動かして、部屋の図を自分の部屋に近づける画面。
struct RoomEditorView: View {
    let hasNights: Bool
    let hasTrial: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var plan: RoomPlan
    @State private var selectedID: Furniture.ID?
    @State private var isConfirmingDiscard = false
    @State private var isSaveFailed = false

    private let original: RoomPlan

    init(furniture: [Furniture], hasNights: Bool, hasTrial: Bool = false, selectedID: Furniture.ID? = nil) {
        self.hasNights = hasNights
        self.hasTrial = hasTrial
        original = RoomPlan(furniture: furniture)
        _plan = State(initialValue: original)
        _selectedID = State(initialValue: selectedID)
    }

    var body: some View {
        NavigationStack {
            // 図は動かさず、下だけをスクロールする。家具を引く動きと混ざらないようにするため。
            VStack(spacing: 0) {
                FurnitureMap(plan: $plan, selectedID: $selectedID)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if let item = plan[selectedID] {
                            FurnitureControls(plan: $plan, item: item) { selectedID = nil }
                        } else {
                            Text("家具を指で動かして、自分の部屋に近づける。だいたいでいい。")
                        }
                        AddFurnitureMenu { selectedID = plan.add($0) }
                        if hasNights {
                            Text("前の夜の印は、置いた位置のまま残る。場所の名前と晩の数は、直した図で数え直す。")
                                .font(.system(.subheadline, design: .rounded))
                        }
                        if hasTrial {
                            Text("ためしている場所は、答えが出るまで、始めたときの図のまま数える。")
                                .font(.system(.subheadline, design: .rounded))
                        }
                    }
                    .font(.system(.body, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .foregroundStyle(Color.ink)
            .background(Color.ground, ignoresSafeAreaEdges: .all)
            .navigationTitle("部屋の図")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("やめる") {
                        if plan == original { dismiss() } else { isConfirmingDiscard = true }
                    }
                    .confirmationDialog("直した所を捨てますか？", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
                        Button("捨てる", role: .destructive) { dismiss() }
                        Button("直すのを続ける", role: .cancel) {}
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存", action: save)
                }
            }
        }
        .tint(.controlAccent)
        .alert("保存できなかった", isPresented: $isSaveFailed) {
            Button("閉じる") {}
        } message: {
            Text("直した図は残っています。もう一度「保存」を押してください。")
        }
    }

    private func save() {
        do {
            try modelContext.saveRoom(plan.finished)
            dismiss()
        } catch {
            isSaveFailed = true
        }
    }
}

/// 家具を引いて動かせる部屋の図。
private struct FurnitureMap: View {
    @Binding var plan: RoomPlan
    @Binding var selectedID: Furniture.ID?

    /// 引き始めたときの位置。
    @State private var dragOrigin: RoomPoint?

    /// VoiceOver で1回に動かす幅。
    private static let step = 20.0

    var body: some View {
        let room = plan.room
        RoomCanvas(room: room)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / room.width
                    ForEach(room.furniture.filter(\.kind.isUnderlay) + room.furniture.filter { !$0.kind.isUnderlay }) { item in
                        handle(for: item, scale: scale)
                    }
                    ForEach(room.spots(of: plan[selectedID])) { spot in
                        Circle()
                            .fill(Color.pile)
                            .stroke(.white, lineWidth: 2)
                            .frame(width: 14, height: 14)
                            .position(x: spot.point.x * scale, y: spot.point.y * scale)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
            }
            .frame(maxWidth: 520)
    }

    private func handle(for item: Furniture, scale: Double) -> some View {
        let isSelected = item.id == selectedID
        let size = item.size
        return RoundedRectangle(cornerRadius: 9)
            .strokeBorder(isSelected ? Color.pinOutline : .clear, lineWidth: 3)
            .frame(width: size.width * scale + 8, height: size.height * scale + 8)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(.rect)
            .gesture(
                // 動く家具の中で測ると揺れるので、画面全体で測る。
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { value in
                        selectedID = item.id
                        let origin = dragOrigin ?? item.center
                        dragOrigin = origin
                        guard value.translation != .zero else { return }
                        plan.move(item.id, to: RoomPoint(
                            x: origin.x + value.translation.width / scale,
                            y: origin.y + value.translation.height / scale
                        ))
                    }
                    .onEnded { _ in dragOrigin = nil }
            )
            .position(x: item.center.x * scale, y: item.center.y * scale)
            .accessibilityElement()
            .accessibilityLabel(item.name)
            .accessibilityValue(item.areaName)
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { selectedID = item.id }
            .accessibilityAction(named: "左へ動かす") { nudge(item, x: -Self.step) }
            .accessibilityAction(named: "右へ動かす") { nudge(item, x: Self.step) }
            .accessibilityAction(named: "奥へ動かす") { nudge(item, y: -Self.step) }
            .accessibilityAction(named: "手前へ動かす") { nudge(item, y: Self.step) }
    }

    private func nudge(_ item: Furniture, x: Double = 0, y: Double = 0) {
        selectedID = item.id
        plan.move(item.id, to: RoomPoint(x: item.center.x + x, y: item.center.y + y))
    }
}

/// 選んだ家具の名前・向き・削除。
private struct FurnitureControls: View {
    @Binding var plan: RoomPlan
    let item: Furniture
    let onRemove: () -> Void

    @State private var isRenaming = false
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(item.name)
                .font(.system(.title3, design: .rounded).bold())
                .accessibilityAddTraits(.isHeader)
            Text(spotNote)
                .font(.system(.subheadline, design: .rounded))
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { buttons }
                VStack(spacing: 8) { buttons }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 14))
        .alert("名前を変える", isPresented: $isRenaming) {
            TextField(item.kind.label, text: $name)
            Button("決める") { plan.rename(item.id, to: name) }
            Button("やめる", role: .cancel) {}
        } message: {
            Text("「\(item.kind.label)の前」のような、場所の名前にも使います。")
        }
    }

    private var spotNote: String {
        let names = plan.room.spots(of: item).map(\.name)
        return names.isEmpty
            ? "ここの印は、近くの場所にまとめて数える。"
            : "数える場所: \(names.joined(separator: "、"))"
    }

    @ViewBuilder
    private var buttons: some View {
        button("名前", systemImage: "pencil") {
            name = item.name
            isRenaming = true
        }
        .accessibilityLabel("名前を変える")
        if item.kind != .entrance {
            button("回す", systemImage: "rotate.right") { plan.turn(item.id) }
        }
        button("消す", systemImage: "trash") {
            plan.remove(item.id)
            onRemove()
        }
    }

    private func button(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(.subheadline, design: .rounded).bold())
                .lineLimit(1)
                .foregroundStyle(Color.controlAccent)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(Color.controlAccent, lineWidth: 1.5) }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private struct AddFurnitureMenu: View {
    let onAdd: (Furniture.Kind) -> Void

    var body: some View {
        Menu {
            ForEach(Furniture.Kind.allCases, id: \.self) { kind in
                Button(kind.label) { onAdd(kind) }
            }
        } label: {
            Label("家具を足す", systemImage: "plus")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(Color.action, in: .rect(cornerRadius: 14))
        }
    }
}

private extension Room {
    /// その家具から作った場所。近い場所にまとめられていれば無い。
    func spots(of item: Furniture?) -> [Spot] {
        guard let item else { return [] }
        return spots.filter { $0.id.hasPrefix("\(item.id)-") }
    }
}

private extension Furniture {
    /// 「部屋の左奥」のような、おおよその位置。
    var areaName: String {
        Room.openFloor.min { $0.point.distance(to: center) < $1.point.distance(to: center) }?.name ?? ""
    }
}

#if DEBUG
#Preview {
    RoomEditorView(furniture: Room.template.furniture, hasNights: true, selectedID: "sofa")
        .modelContainer(for: RoomRecord.self, inMemory: true)
}
#endif
