import SwiftUI

/// 画面の下に、いつも見えているボタン。
struct BottomActions: View {
    let primary: String
    let onPrimary: () -> Void
    var secondary = ""
    var onSecondary: (() -> Void)?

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
