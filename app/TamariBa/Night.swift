import Foundation

/// 床に残る物の種類。名前は保存に使うので変えない。
enum ItemKind: String, Codable, CaseIterable, Hashable, Sendable {
    case toy
    case clothes
    case bag
    case paper

    var label: String {
        switch self {
        case .toy: "おもちゃ"
        case .clothes: "服"
        case .bag: "かばん"
        case .paper: "本と紙"
        }
    }
}

/// 床に残った物の印。場所の名前ではなく置いた位置を持ち、部屋の図を直しても数え直せるようにする。
struct Mark: Codable, Equatable, Sendable {
    let point: RoomPoint
    let kind: ItemKind
}

/// 1晩の記録。印が空なら「何も残らなかった夜」。記録しなかった夜は、この値そのものが無い。
struct Night: Equatable, Sendable {
    let day: NightDay
    let marks: [Mark]

    /// どこに残ったかの一文。
    func summary(in room: Room) -> String {
        let ids = Set(marks.compactMap { room.nearestSpot(to: $0.point)?.id })
        let names = room.spots.filter { ids.contains($0.id) }.map(\.name)
        return switch names.count {
        case 0: "床に何も残らなかった"
        case 1, 2: names.joined(separator: "と、") + "に残った"
        default: "\(names[0])など、\(names.count)か所に残った"
        }
    }
}
