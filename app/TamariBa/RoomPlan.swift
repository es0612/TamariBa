import Foundation

/// 直している途中の部屋の図。家具は、いつも部屋の中に収まる。
struct RoomPlan: Equatable, Sendable {
    private(set) var furniture: [Furniture]

    init(furniture: [Furniture]) {
        self.furniture = furniture
    }

    var room: Room { Room(furniture: furniture) }

    subscript(id: Furniture.ID?) -> Furniture? {
        furniture.first { $0.id == id }
    }

    /// 部屋のまんなかに足す。同じ種類がもうあれば「ソファ2」のように分ける。
    @discardableResult
    mutating func add(_ kind: Furniture.Kind, id: Furniture.ID = UUID().uuidString) -> Furniture.ID {
        var name = kind.label
        var number = 2
        while furniture.contains(where: { $0.name == name }) {
            name = "\(kind.label)\(number)"
            number += 1
        }
        let center = RoomPoint(x: Room.standardWidth / 2, y: Room.standardHeight / 2)
        furniture.append(Furniture(id: id, kind: kind, name: name, center: center, facing: .down))
        if kind == .entrance {
            move(id, to: RoomPoint(x: center.x, y: Room.standardHeight))
        }
        return id
    }

    mutating func remove(_ id: Furniture.ID) {
        furniture.removeAll { $0.id == id }
    }

    /// 動かす。部屋からはみ出す分は戻し、入口はいちばん近い壁につける。
    mutating func move(_ id: Furniture.ID, to point: RoomPoint) {
        update(id) { item in
            if item.kind == .entrance {
                item.attachToWall(near: point)
                return
            }
            item.center = point
            item.keepInside()
            // 壁を向いたら、部屋の側へ向け直す。
            if !item.facesFloor {
                item.facing = item.facing.opposite
            }
        }
    }

    /// 時計回りに回す。壁を向く向きは飛ばす。入口の向きは壁で決まるので回さない。
    mutating func turn(_ id: Furniture.ID) {
        update(id) { item in
            guard item.kind != .entrance else { return }
            for _ in Furniture.Facing.allCases {
                item.facing = item.facing.turned
                item.keepInside()
                if item.facesFloor { return }
            }
        }
    }

    mutating func rename(_ id: Furniture.ID, to name: String) {
        update(id) { $0.name = name }
    }

    /// 保存する形。空のままの名前は、種類の名前にする。
    var finished: [Furniture] {
        furniture.map { item in
            var item = item
            item.name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if item.name.isEmpty { item.name = item.kind.label }
            return item
        }
    }

    private mutating func update(_ id: Furniture.ID, _ change: (inout Furniture) -> Void) {
        guard let index = furniture.firstIndex(where: { $0.id == id }) else { return }
        change(&furniture[index])
    }
}

private extension Furniture {
    var facesFloor: Bool {
        Room.isOnFloor(front(gap: Room.frontGap))
    }

    mutating func keepInside() {
        let size = self.size
        center.x = min(max(center.x, Room.wall + size.width / 2), Room.standardWidth - Room.wall - size.width / 2)
        center.y = min(max(center.y, Room.wall + size.height / 2), Room.standardHeight - Room.wall - size.height / 2)
    }

    mutating func attachToWall(near point: RoomPoint) {
        let walls: [(distance: Double, facing: Facing)] = [
            (point.y, .down),
            (Room.standardWidth - point.x, .left),
            (Room.standardHeight - point.y, .up),
            (point.x, .right),
        ]
        facing = walls.min { $0.distance < $1.distance }?.facing ?? .up
        let depth = kind.size.height / 2
        let reach = Room.wall + kind.size.width / 2
        let x = min(max(point.x, reach), Room.standardWidth - reach)
        let y = min(max(point.y, reach), Room.standardHeight - reach)
        center = switch facing {
        case .down: RoomPoint(x: x, y: depth)
        case .left: RoomPoint(x: Room.standardWidth - depth, y: y)
        case .up: RoomPoint(x: x, y: Room.standardHeight - depth)
        case .right: RoomPoint(x: depth, y: y)
        }
    }
}
