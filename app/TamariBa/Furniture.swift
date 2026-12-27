import Foundation

/// 部屋に置いてある物。大きさは種類ごとに決まっていて、位置と向きだけを変えられる。
struct Furniture: Identifiable, Codable, Equatable, Sendable {
    /// 名前は保存に使うので変えない。
    enum Kind: String, Codable, CaseIterable, Hashable, Sendable {
        case sofa
        case television
        case diningTable
        case lowTable
        case shelf
        case box
        case rug
        case entrance
    }

    /// 正面の向き。図では上が部屋の奥。名前は保存に使うので変えない。
    enum Facing: String, Codable, CaseIterable, Sendable {
        case down
        case left
        case up
        case right
    }

    let id: String
    let kind: Kind
    var name: String
    var center: RoomPoint
    var facing: Facing

    var size: (width: Double, height: Double) {
        let base = kind.size
        return facing.isSideways ? (base.height, base.width) : base
    }

    /// 正面のほうへ、家具のふちから `gap` だけ離れた位置。
    func front(gap: Double) -> RoomPoint {
        let reach = kind.size.height / 2 + gap
        let direction = facing.direction
        return RoomPoint(x: center.x + direction.x * reach, y: center.y + direction.y * reach)
    }

    func back(gap: Double) -> RoomPoint {
        let reach = kind.size.height / 2 + gap
        let direction = facing.direction
        return RoomPoint(x: center.x - direction.x * reach, y: center.y - direction.y * reach)
    }
}

extension Furniture.Facing {
    /// 時計回りに90度回した向き。
    var turned: Self {
        switch self {
        case .down: .left
        case .left: .up
        case .up: .right
        case .right: .down
        }
    }

    var opposite: Self { turned.turned }

    var isSideways: Bool { self == .left || self == .right }

    /// 下向きから、時計回りに何度か。
    var degrees: Double {
        switch self {
        case .down: 0
        case .left: 90
        case .up: 180
        case .right: 270
        }
    }

    var direction: RoomPoint {
        switch self {
        case .down: RoomPoint(x: 0, y: 1)
        case .left: RoomPoint(x: -1, y: 0)
        case .up: RoomPoint(x: 0, y: -1)
        case .right: RoomPoint(x: 1, y: 0)
        }
    }
}

extension Furniture.Kind {
    var label: String {
        switch self {
        case .sofa: "ソファ"
        case .television: "テレビ"
        case .diningTable: "テーブル"
        case .lowTable: "ローテーブル"
        case .shelf: "たな"
        case .box: "箱"
        case .rug: "ラグ"
        case .entrance: "入口"
        }
    }

    /// 下を向いているときの大きさ。
    var size: (width: Double, height: Double) {
        switch self {
        case .sofa: (126, 42)
        case .television: (110, 20)
        case .diningTable: (90, 64)
        case .lowTable: (58, 36)
        case .shelf: (78, 18)
        case .box: (34, 26)
        case .rug: (122, 96)
        case .entrance: (58, 12)
        }
    }

    /// 敷く物と入口は、ほかの家具の下に描く。
    var isUnderlay: Bool { self == .rug || self == .entrance }
}
