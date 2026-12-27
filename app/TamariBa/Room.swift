import Foundation

/// 部屋の図の上の位置。左上が原点で、単位は部屋の図の中だけのもの。
struct RoomPoint: Codable, Equatable, Sendable {
    var x: Double
    var y: Double

    func distance(to other: RoomPoint) -> Double {
        hypot(x - other.x, y - other.y)
    }
}

/// 物がたまるかを見る、名前のついた場所。
struct Spot: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let point: RoomPoint
}

struct Room: Equatable, Sendable {
    static let standardWidth = 320.0
    static let standardHeight = 312.0
    static let wall = 10.0

    let width: Double
    let height: Double
    let furniture: [Furniture]
    let spots: [Spot]

    /// その位置にいちばん近い場所。
    func nearestSpot(to point: RoomPoint) -> Spot? {
        spots.min { $0.point.distance(to: point) < $1.point.distance(to: point) }
    }
}

extension Room {
    /// 家具から、場所の名前を作る。
    init(furniture: [Furniture]) {
        self.init(
            width: Self.standardWidth,
            height: Self.standardHeight,
            furniture: furniture,
            spots: Self.spots(around: furniture)
        )
    }

    /// 家具の正面で、印を数える場所までの間。
    static let frontGap = 22.0
    private static let backGap = 16.0
    /// 壁にこれより近い位置は、床が無いとみなす。
    private static let floorMargin = 20.0
    /// これより近い場所は、図の上で重なるので1つにまとめる。
    private static let mergeDistance = 40.0
    /// 家具の場所からこれより離れた床には、「部屋の奥」のような名前をつける。
    private static let openFloorDistance = 60.0

    static func isOnFloor(_ point: RoomPoint) -> Bool {
        (floorMargin...(standardWidth - floorMargin)).contains(point.x)
            && (floorMargin...(standardHeight - floorMargin)).contains(point.y)
    }

    private static func spots(around furniture: [Furniture]) -> [Spot] {
        var spots: [Spot] = []

        func add(_ spot: Spot, awayFrom distance: Double) {
            guard isOnFloor(spot.point),
                  spots.allSatisfy({ $0.point.distance(to: spot.point) >= distance })
            else { return }
            spots.append(spot)
        }

        // まとめるときに残る名前は、種類の並び順で決める。
        for kind in Furniture.Kind.allCases {
            for item in furniture where item.kind == kind {
                for spot in item.spotCandidates(frontGap: frontGap, backGap: backGap) {
                    add(spot, awayFrom: mergeDistance)
                }
            }
        }
        for spot in openFloor {
            add(spot, awayFrom: openFloorDistance)
        }
        return spots
    }

    /// 部屋を縦横3つずつに分けた、家具によらない名前。
    static let openFloor: [Spot] = {
        let rows = [("back", "奥"), ("middle", ""), ("near", "手前")]
        let columns = [("left", "左"), ("center", ""), ("right", "右")]
        return rows.enumerated().flatMap { row, vertical in
            columns.enumerated().map { column, horizontal in
                let name = horizontal.1 + vertical.1
                return Spot(
                    id: "floor-\(vertical.0)-\(horizontal.0)",
                    name: "部屋の" + (name.isEmpty ? "まんなか" : name),
                    point: RoomPoint(
                        x: standardWidth * (Double(column) * 2 + 1) / 6,
                        y: standardHeight * (Double(row) * 2 + 1) / 6
                    )
                )
            }
        }
    }()
}

private extension Furniture {
    func spotCandidates(frontGap: Double, backGap: Double) -> [Spot] {
        let front = self.front(gap: frontGap)
        return switch kind {
        case .television, .shelf, .entrance:
            [Spot(id: "\(id)-front", name: "\(name)の前", point: front)]
        case .sofa:
            [
                Spot(id: "\(id)-front", name: "\(name)の前", point: front),
                Spot(id: "\(id)-back", name: "\(name)の裏", point: back(gap: backGap)),
            ]
        case .diningTable, .lowTable, .box:
            [Spot(id: "\(id)-front", name: "\(name)のまわり", point: front)]
        case .rug:
            [Spot(id: "\(id)-top", name: "\(name)の上", point: center)]
        }
    }
}
