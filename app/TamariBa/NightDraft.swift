import Foundation

/// 記録する前の、つけている途中の印。
struct NightDraft: Equatable, Sendable {
    /// 印の大きさ（半径）。この中をさわると、その印が消える。
    static let markRadius = 19.0
    /// 印が壁にかからないように、部屋の端からあける幅。
    private static let margin = 30.0

    private(set) var marks: [Mark]

    init(marks: [Mark] = []) {
        self.marks = marks
    }

    /// 図をさわる。印の上なら消し、それ以外なら、さわった所に印をつける。
    mutating func touch(_ point: RoomPoint, kind: ItemKind, in room: Room) {
        // 重なっていたら、上に見えている新しいほうを消す。
        if let index = marks.lastIndex(where: { $0.point.distance(to: point) <= Self.markRadius }) {
            marks.remove(at: index)
            return
        }
        marks.append(Mark(point: RoomPoint(
            x: min(max(point.x, Self.margin), room.width - Self.margin),
            y: min(max(point.y, Self.margin), room.height - Self.margin)
        ), kind: kind))
    }

    /// 図を見ずに、場所の名前で選ぶ。印があればその場所の分を全部消し、無ければつける。
    mutating func toggle(_ spot: Spot, kind: ItemKind, in room: Room) {
        if kinds(at: spot, in: room).isEmpty {
            marks.append(Mark(point: spot.point, kind: kind))
        } else {
            marks.removeAll { room.nearestSpot(to: $0.point)?.id == spot.id }
        }
    }

    func kinds(at spot: Spot, in room: Room) -> [ItemKind] {
        marks.filter { room.nearestSpot(to: $0.point)?.id == spot.id }.map(\.kind)
    }
}
