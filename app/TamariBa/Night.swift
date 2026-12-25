import Foundation

/// 床に残る物の種類。
enum ItemKind: CaseIterable, Hashable, Sendable {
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
struct Mark: Equatable, Sendable {
    let point: RoomPoint
    let kind: ItemKind
}

/// 1晩の記録。印が空なら「何も残らなかった夜」。記録しなかった夜は、この値そのものが無い。
struct Night: Equatable, Sendable {
    let date: Date
    let marks: [Mark]
}
