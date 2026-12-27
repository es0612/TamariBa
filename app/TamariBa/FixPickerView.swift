import SwiftData
import SwiftUI

/// たまる場所の置き方を、どう変えるかを1つ選ぶ画面。
struct FixPickerView: View {
    let spot: Spot
    let room: Room
    let nights: [Night]
    let onStart: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var fix = Fix.moveBox
    @State private var isSaveFailed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(spot.name)で、変えるのは1つだけ")
                        .font(.system(.title2, design: .rounded).bold())
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Fix.allCases, id: \.self) { choice in
                        FixButton(fix: choice, isSelected: choice == fix) { fix = choice }
                    }
                    Text("2つ同時に変えると、どちらが効いたか分からなくなる。だから次の7晩は、これだけ。")
                        .font(.system(.subheadline, design: .rounded))
                }
                .padding(16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                BottomActions(primary: "\(startsTonight ? "今夜" : "次の夜")から7晩ためす", onPrimary: start)
            }
            .foregroundStyle(Color.ink)
            .background(Color.ground, ignoresSafeAreaEdges: .all)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("やめる") { dismiss() }
                }
            }
        }
        .tint(.controlAccent)
        .alert("始められなかった", isPresented: $isSaveFailed) {
            Button("閉じる") {}
        } message: {
            Text("もう一度押してください。")
        }
    }

    private var today: NightDay { NightDay(containing: .now) }

    private var startsTonight: Bool {
        Trial.firstNight(today: today, nights: nights) == today
    }

    private func start() {
        do {
            try modelContext.start(Trial(
                spotID: spot.id, fix: fix,
                firstNight: Trial.firstNight(today: today, nights: nights),
                furniture: room.furniture
            ))
            dismiss()
            onStart()
        } catch {
            isSaveFailed = true
        }
    }
}

private struct FixButton: View {
    let fix: Fix
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: fix.systemImage)
                    .font(.title2)
                    .foregroundStyle(Color.controlAccent)
                    .frame(width: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(fix.label)
                        .font(.system(.headline, design: .rounded))
                    Text(fix.detail)
                        .font(.system(.subheadline, design: .rounded))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .frame(minHeight: 64)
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

#if DEBUG
#Preview {
    FixPickerView(spot: Room.template.spots[0], room: .template, nights: .sample) {}
        .modelContainer(for: TrialRecord.self, inMemory: true)
}
#endif
