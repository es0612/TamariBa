import SwiftUI

/// 直近の夜を重ねて、物がたまる場所を見る画面。
struct PileMapView: View {
    private let room: Room
    private let overlay: NightOverlay
    private let keptFixes: [Spot.ID: Fix]
    private let hasTrial: Bool
    private let onEditRoom: () -> Void
    private let onChange: (Spot) -> Void
    private let onShowTrial: () -> Void
    @State private var selectedID: Spot.ID?

    init(
        room: Room,
        nights: [Night],
        selectedID: Spot.ID? = nil,
        keptFixes: [Spot.ID: Fix] = [:],
        hasTrial: Bool = false,
        onEditRoom: @escaping () -> Void = {},
        onChange: @escaping (Spot) -> Void = { _ in },
        onShowTrial: @escaping () -> Void = {}
    ) {
        self.room = room
        self.keptFixes = keptFixes
        self.hasTrial = hasTrial
        self.onEditRoom = onEditRoom
        self.onChange = onChange
        self.onShowTrial = onShowTrial
        overlay = NightOverlay(room: room, nights: nights)
        _selectedID = State(initialValue: selectedID)
    }

    /// 選んだ場所。選んでいなければ、いちばんたまる場所。
    private var selected: NightOverlay.Pile? {
        overlay.piles.first { $0.id == selectedID } ?? overlay.piles.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PileHeadline(overlay: overlay, pile: selected, onEditRoom: onEditRoom)
                PileMap(room: room, overlay: overlay, selected: selected) { selectedID = $0 }
                if let selected {
                    PileDetail(pile: selected, keptFix: keptFixes[selected.id])
                }
            }
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // ためせるのは1つだけなので、途中なら新しく始めさせない。
            if hasTrial {
                BottomActions(primary: "ためしている置き方を見る", onPrimary: onShowTrial)
            } else if let selected {
                BottomActions(primary: "ここの置き方を1つ変える") { onChange(selected.spot) }
            }
        }
        .foregroundStyle(Color.ink)
        .background(Color.ground, ignoresSafeAreaEdges: .all)
    }
}

/// 選んだ場所の名前と、晩の数。
private struct PileHeadline: View {
    let overlay: NightOverlay
    let pile: NightOverlay.Pile?
    let onEditRoom: () -> Void

    var body: some View {
        ScreenHeadline(lead: lead, title: title, titleStyle: .largeTitle, note: note, onEditRoom: onEditRoom)
    }

    private var lead: String? {
        guard let pile else { return nil }
        // 選び直しても行数を変えず、下の図を動かさない。
        guard overlay.top.contains(pile) else { return "選んだ場所" }
        return overlay.top.count == 1 ? "いちばんたまるのは" : "いちばんたまる場所の1つ"
    }

    private var title: String {
        if let pile { return pile.spot.name }
        return overlay.nightCount == 0 ? "まだ、夜の記録がない" : "どこにも残っていない"
    }

    private var note: String {
        if let pile {
            return "この\(overlay.nightCount)晩で、\(pile.count)晩。数字は、物が残った晩の数。"
        }
        return overlay.nightCount == 0
            ? "何晩か重ねると、たまる場所が見えてくる。"
            : "この\(overlay.nightCount)晩は、床に何も残らなかった。"
    }
}

/// 部屋の図に、場所ごとの晩の数を重ねたもの。
private struct PileMap: View {
    let room: Room
    let overlay: NightOverlay
    let selected: NightOverlay.Pile?
    let onSelect: (Spot.ID) -> Void

    var body: some View {
        RoomCanvas(room: room)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / room.width
                    ForEach(overlay.piles) { pile in
                        PilePin(
                            pile: pile,
                            nightCount: overlay.nightCount,
                            scale: scale,
                            isSelected: pile == selected
                        ) { onSelect(pile.id) }
                            .position(x: pile.spot.point.x * scale, y: pile.spot.point.y * scale)
                    }
                }
            }
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
    }
}

/// 晩の数を書いた丸。多いほど大きい。
private struct PilePin: View {
    let pile: NightOverlay.Pile
    let nightCount: Int
    let scale: Double
    let isSelected: Bool
    let action: () -> Void

    private var diameter: Double {
        (20 + Double(pile.count) * 5.4) * scale
    }

    var body: some View {
        Button(action: action) {
            Text("\(pile.count)")
                .font(.system(size: 17 * scale, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: diameter, height: diameter)
                .background(Color.pile.opacity(isSelected ? 1 : 0.85), in: .circle)
                .overlay {
                    Circle().stroke(isSelected ? Color.pinOutline : .white, lineWidth: isSelected ? 4 : 2)
                }
                .frame(width: max(diameter, 44), height: max(diameter, 44))
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(pile.spot.name)
        .accessibilityValue("\(nightCount)晩のうち\(pile.count)晩")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// 選んだ場所の、夜ごとの並び。
private struct PileDetail: View {
    let pile: NightOverlay.Pile
    let keptFix: Fix?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    most
                    Spacer(minLength: 12)
                    order
                }
                VStack(alignment: .leading, spacing: 4) {
                    most
                    order
                }
            }
            NightStrip(nights: pile.nights)
            if let keptFix {
                Text("残した置き方: \(keptFix.label)")
                    .font(.system(.subheadline, design: .rounded))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 14))
    }

    @ViewBuilder
    private var most: some View {
        if let kind = pile.mostKind {
            Text("多いのは、\(kind.label)")
                .font(.system(.headline, design: .rounded))
        }
    }

    private var order: some View {
        Text("左が古い夜")
            .font(.system(.subheadline, design: .rounded))
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview("13晩") {
    PileMapView(room: .template, nights: .sample)
}

#Preview("3晩") {
    PileMapView(room: .template, nights: Array([Night].sample.prefix(3)))
}

#Preview("記録なし") {
    PileMapView(room: .template, nights: [])
}
#endif
