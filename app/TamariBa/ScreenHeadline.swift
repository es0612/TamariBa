import SwiftUI

/// 画面の見出しと、部屋の図を直す入口。
struct ScreenHeadline: View {
    let lead: String?
    let title: String
    var titleStyle = Font.TextStyle.title
    let note: String
    let onEditRoom: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(lead ?? "")
                    .font(.system(.headline, design: .rounded))
                    .accessibilityHidden(lead == nil)
                Spacer(minLength: 8)
                editButton
            }
            Text(title)
                .font(.system(titleStyle, design: .rounded).bold())
                .accessibilityAddTraits(.isHeader)
            Text(note)
                .font(.system(.subheadline, design: .rounded))
        }
    }

    private var editButton: some View {
        Button(action: onEditRoom) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    Image(systemName: "sofa")
                } else {
                    Label("部屋を直す", systemImage: "sofa")
                }
            }
            .font(.system(.subheadline, design: .rounded).bold())
            .foregroundStyle(Color.controlAccent)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        // 文字の高さは変えずに、さわれる所だけを広げる。
        .padding(.vertical, -12)
        .accessibilityLabel("部屋の図を直す")
    }
}
