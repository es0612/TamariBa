import SwiftUI

/// 夜ごとに、物が残ったかの並び。左が古い夜で、まだ無い夜は点線にする。
struct NightStrip: View {
    let nights: [Bool]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<NightOverlay.window, id: \.self) { index in
                let shape = RoundedRectangle(cornerRadius: 7)
                Group {
                    if index >= nights.count {
                        shape.strokeBorder(Color.ink.opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                    } else {
                        shape.fill(nights[index] ? Color.pile : .clearNight)
                    }
                }
                .frame(height: 30)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("古い夜から順に")
        .accessibilityValue(nights.map { $0 ? "残った" : "なし" }.joined(separator: "、"))
    }
}
