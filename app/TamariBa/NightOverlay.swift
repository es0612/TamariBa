import Foundation

/// 記録した直近の夜を重ねて、場所ごとに物が残った晩を数えたもの。
struct NightOverlay: Equatable, Sendable {
    /// 重ねる晩の数。
    static let window = 7

    /// 1つの場所に、物が残った晩。
    struct Pile: Identifiable, Equatable, Sendable {
        let spot: Spot
        /// 重ねた夜ごとに、物が残ったか。古い夜が先。
        let nights: [Bool]
        /// いちばん多かった物。並んだら、新しい夜に残っていたほう。
        let mostKind: ItemKind?

        var id: Spot.ID { spot.id }

        /// 物が残った晩の数。印の数ではない。
        var count: Int { nights.count(where: { $0 }) }
    }

    /// 重ねた晩の数。記録が少ないうちは `window` より小さい。
    let nightCount: Int
    /// 物が残った場所。晩の数が多い順。1晩も残らなかった場所は入らない。
    let piles: [Pile]

    init(room: Room, nights: [Night]) {
        let recent = nights.sorted { $0.date < $1.date }.suffix(Self.window)
        let kindsByNight = recent.map { night in
            Dictionary(grouping: night.marks) { room.nearestSpot(to: $0.point)?.id }
                .mapValues { $0.map(\.kind) }
        }
        nightCount = recent.count
        let found = room.spots
            .map { spot in
                let kinds = kindsByNight.map { $0[spot.id] ?? [] }
                return Pile(spot: spot, nights: kinds.map { !$0.isEmpty }, mostKind: Self.mostKind(in: kinds.flatMap { $0 }))
            }
            .filter { $0.count > 0 }
        // 同じ数なら、部屋に書いてある順のままにする。
        piles = found.enumerated()
            .sorted { ($1.element.count, $0.offset) < ($0.element.count, $1.offset) }
            .map(\.element)
    }

    /// いちばんたまる場所。同じ数で並んだら、その全部。
    var top: [Pile] {
        piles.filter { $0.count == piles.first?.count }
    }

    private static func mostKind(in kinds: [ItemKind]) -> ItemKind? {
        var counts: [ItemKind: Int] = [:]
        var last: [ItemKind: Int] = [:]
        for (index, kind) in kinds.enumerated() {
            counts[kind, default: 0] += 1
            last[kind] = index
        }
        return counts.keys.max {
            (counts[$0, default: 0], last[$0, default: 0]) < (counts[$1, default: 0], last[$1, default: 0])
        }
    }
}
