import Foundation

/// 置き方の変え方。名前は保存に使うので変えない。
enum Fix: String, Codable, CaseIterable, Hashable, Sendable {
    case moveBox
    case hang
    case shelf
    case halve

    var label: String {
        switch self {
        case .moveBox: "しまう箱を、ここへ動かす"
        case .hang: "上にかける"
        case .shelf: "1段、上に作る"
        case .halve: "出す数を、半分にする"
        }
    }

    var detail: String {
        switch self {
        case .moveBox: "落ちる場所のほうに、箱を合わせる"
        case .hang: "壁にフックをつけ、床に下ろさない"
        case .shelf: "小さい台を置き、縦に逃がす"
        case .halve: "残りは見えない所で休ませる"
        }
    }

    var systemImage: String {
        switch self {
        case .moveBox: "shippingbox.fill"
        case .hang: "hanger"
        case .shelf: "square.stack.3d.up.fill"
        case .halve: "circle.lefthalf.filled"
        }
    }
}

/// 1か所の置き方を1つだけ変えて、ためしていること。
struct Trial: Equatable, Sendable {
    let spotID: Spot.ID
    let fix: Fix
    /// 変えた後として数え始める夜。
    let firstNight: NightDay
    /// 始めたときの部屋の図。途中で図を直しても、前と後を同じ場所の分け方で数える。
    let furniture: [Furniture]

    /// 今夜をもう記録していたら、その分は変える前なので、次の夜から数える。
    static func firstNight(today: NightDay, nights: [Night]) -> NightDay {
        nights.contains { $0.day == today } ? today.next : today
    }

    var room: Room { Room(furniture: furniture) }

    var spot: Spot? {
        room.spots.first { $0.id == spotID }
    }

    /// 変える前と後の、記録した夜だけを比べる。
    func comparison(of nights: [Night]) -> Comparison {
        let room = self.room
        let sorted = nights.sorted { $0.day < $1.day }
        func isLeft(_ night: Night) -> Bool {
            night.marks.contains { room.nearestSpot(to: $0.point)?.id == spotID }
        }
        return Comparison(
            before: sorted.filter { $0.day < firstNight }.suffix(NightOverlay.window).map(isLeft),
            after: sorted.filter { $0.day >= firstNight }.prefix(NightOverlay.window).map(isLeft)
        )
    }
}

/// 変える前と後の夜。物が残った夜が true で、古い夜が先。
struct Comparison: Equatable, Sendable {
    enum Answer: Equatable, Sendable {
        /// 答えが出るまでに、あと何晩いるか。
        case waiting(Int)
        case fewer
        case same
        case more
    }

    let before: [Bool]
    let after: [Bool]

    /// 残った晩の割合が、25ポイント以上動いたら「減った」「増えた」とする。
    var answer: Answer {
        let remaining = NightOverlay.window - after.count
        guard remaining <= 0 else { return .waiting(remaining) }
        guard !before.isEmpty else { return .same }
        // 割り算のずれを避けて、分母をかけた整数で比べる。
        let drop = before.leftCount * after.count - after.leftCount * before.count
        let threshold = before.count * after.count
        if drop * 4 >= threshold { return .fewer }
        if -drop * 4 >= threshold { return .more }
        return .same
    }
}

extension [Bool] {
    /// 物が残った晩の数。
    var leftCount: Int { count(where: { $0 }) }
}
