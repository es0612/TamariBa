import Foundation

/// 部屋の図の上の位置。左上が原点で、単位は部屋の図の中だけのもの。
struct RoomPoint: Codable, Equatable, Sendable {
    var x: Double
    var y: Double

    func distance(to other: RoomPoint) -> Double {
        hypot(x - other.x, y - other.y)
    }
}

/// 部屋に置いてある物。図に描くためのもので、数え方には関わらない。
struct Furniture: Equatable, Sendable {
    enum Kind: Hashable, Sendable {
        case television
        case rug
        case lowTable
        case sofa
        case diningTable
        case shelf
        case box
        case entrance
    }

    let kind: Kind
    var name = ""
    let x: Double
    let y: Double
    let width: Double
    let height: Double
}

/// 物がたまるかを見る、名前のついた場所。
struct Spot: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let point: RoomPoint
}

struct Room: Equatable, Sendable {
    let width: Double
    let height: Double
    let furniture: [Furniture]
    let spots: [Spot]

    /// その位置にいちばん近い場所。
    func nearestSpot(to point: RoomPoint) -> Spot? {
        spots.min { $0.point.distance(to: point) < $1.point.distance(to: point) }
    }
}
