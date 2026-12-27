import SwiftUI

/// ためしている置き方の、変える前と後を比べる画面。
struct TrialView: View {
    let trial: Trial
    let nights: [Night]
    let onEnd: (TrialRecord.Ending) -> Void
    /// 元に戻して、同じ場所で別の変え方を選ぶ。
    let onRetry: () -> Void

    @State private var isConfirmingStop = false

    var body: some View {
        let comparison = trial.comparison(of: nights)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                headline(comparison.answer)
                TrialRoom(trial: trial)
                VStack(alignment: .leading, spacing: 12) {
                    row("変える前", comparison.before, empty: "記録なし")
                    row("変えた後", comparison.after, empty: "これから")
                }
                .padding(16)
                .background(Color.card, in: .rect(cornerRadius: 14))
                if let note = note(for: comparison) {
                    Text(note)
                        .font(.system(.subheadline, design: .rounded))
                }
            }
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if case .waiting = comparison.answer {
                stopButton
            } else {
                BottomActions(
                    primary: "この置き方を残す", onPrimary: { onEnd(.kept) },
                    secondary: "元に戻して、別の手にする", onSecondary: onRetry
                )
            }
        }
        .foregroundStyle(Color.ink)
        .background(Color.ground, ignoresSafeAreaEdges: .all)
    }

    private func headline(_ answer: Comparison.Answer) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(trial.spot?.name ?? "ためしている場所")
                .font(.system(.headline, design: .rounded))
            Text(title(for: answer))
                .font(.system(.title, design: .rounded).bold())
            Text("変えたのは1つだけ。「\(trial.fix.label)」")
                .font(.system(.subheadline, design: .rounded))
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func title(for answer: Comparison.Answer) -> String {
        switch answer {
        case .waiting(let nights): "あと\(nights)晩で答えが出る"
        case .fewer: "残る晩が、減った"
        case .same: "あまり変わらない"
        case .more: "残る晩が、増えた"
        }
    }

    private func note(for comparison: Comparison) -> String? {
        if comparison.before.count < NightOverlay.window {
            return "変える前の記録が\(comparison.before.count)晩だけなので、目安として見る。"
        }
        return switch comparison.answer {
        case .same, .more: "この場所には、別の置き方が合うのかもしれない。"
        case .waiting, .fewer: nil
        }
    }

    private func row(_ title: String, _ nights: [Bool], empty: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                Spacer(minLength: 8)
                Text(nights.isEmpty ? empty : "\(nights.count)晩中 \(nights.leftCount)晩")
                    .font(.system(.title3, design: .rounded).bold())
            }
            .font(.system(.headline, design: .rounded))
            .accessibilityElement(children: .combine)
            NightStrip(nights: nights)
                .accessibilityHidden(nights.isEmpty)
        }
    }

    private var stopButton: some View {
        Button("ためすのをやめる") { isConfirmingStop = true }
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(Color.controlAccent)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Color.ground)
            .confirmationDialog("ためすのをやめますか？", isPresented: $isConfirmingStop, titleVisibility: .visible) {
                Button("やめる", role: .destructive) { onEnd(.reverted) }
                Button("続ける", role: .cancel) {}
            } message: {
                Text("夜の記録は残ります。比べている途中の結果は消えます。")
            }
    }
}

/// ためしていないときの画面。
struct NoTrialView: View {
    let onChooseSpot: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("まだ、何もためしていない")
                    .font(.system(.title, design: .rounded).bold())
                    .accessibilityAddTraits(.isHeader)
                Text("たまる場所を1つ選んで、置き方を1つだけ変える。前の7晩と後の7晩を比べると、効いたかが分かる。")
                    .font(.system(.body, design: .rounded))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomActions(primary: "たまり場から選ぶ", onPrimary: onChooseSpot)
        }
        .foregroundStyle(Color.ink)
        .background(Color.ground, ignoresSafeAreaEdges: .all)
    }
}

/// 始めたときの部屋の図に、ためしている場所を示したもの。
private struct TrialRoom: View {
    let trial: Trial

    var body: some View {
        let room = trial.room
        RoomCanvas(room: room)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / room.width
                    if let spot = trial.spot {
                        Image(systemName: trial.fix.systemImage)
                            .font(.system(size: 18 * scale, weight: .bold))
                            .foregroundStyle(Color.action)
                            .frame(width: 44 * scale, height: 44 * scale)
                            .background(.white, in: .circle)
                            .overlay { Circle().stroke(Color.pile, style: StrokeStyle(lineWidth: 4, dash: [6, 4])) }
                            .position(x: spot.point.x * scale, y: spot.point.y * scale)
                            .accessibilityHidden(true)
                    }
                }
            }
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
    }
}

#if DEBUG
#Preview("途中") {
    TrialView(
        trial: Trial(
            spotID: "sofa-front", fix: .moveBox,
            firstNight: NightDay(year: 2026, month: 12, day: 22), furniture: Room.template.furniture
        ),
        nights: .sample, onEnd: { _ in }, onRetry: {}
    )
}

#Preview("ためしていない") {
    NoTrialView {}
}
#endif
