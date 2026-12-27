import Foundation

extension Room {
    /// 部屋の図を作る画面ができるまでの、仮の部屋。
    static let sample = Room(
        width: 320,
        height: 312,
        furniture: [
            Furniture(kind: .entrance, name: "入口", x: 232, y: 300, width: 58, height: 12),
            Furniture(kind: .rug, x: 42, y: 66, width: 122, height: 96),
            Furniture(kind: .television, name: "テレビ", x: 42, y: 12, width: 110, height: 20),
            Furniture(kind: .lowTable, x: 74, y: 84, width: 58, height: 36),
            Furniture(kind: .sofa, name: "ソファ", x: 40, y: 172, width: 126, height: 42),
            Furniture(kind: .diningTable, name: "テーブル", x: 202, y: 56, width: 90, height: 64),
            Furniture(kind: .shelf, x: 292, y: 166, width: 18, height: 78),
            Furniture(kind: .box, name: "おもちゃ箱", x: 14, y: 252, width: 34, height: 26),
        ],
        spots: [
            Spot(id: "television", name: "テレビの前", point: RoomPoint(x: 95, y: 52)),
            Spot(id: "sofa-front", name: "ソファの前", point: RoomPoint(x: 100, y: 150)),
            Spot(id: "sofa-back", name: "ソファの裏", point: RoomPoint(x: 112, y: 226)),
            Spot(id: "entrance", name: "入口の横", point: RoomPoint(x: 206, y: 262)),
            Spot(id: "chair", name: "いすの下", point: RoomPoint(x: 246, y: 142)),
            Spot(id: "shelf", name: "本だなの前", point: RoomPoint(x: 264, y: 206)),
            Spot(id: "toy-box", name: "おもちゃ箱のまわり", point: RoomPoint(x: 66, y: 264)),
        ]
    )
}

extension [Night] {
    /// 「今夜の床」の画面ができるまでの、仮の13晩。
    static let sample: [Night] = {
        // 場所ごとに、物が残った晩を 1 で書く。左が古い夜。
        let rows: [(String, ItemKind, String)] = [
            ("television", .paper, "0010010010010"),
            ("sofa-front", .toy, "1101111011111"),
            ("sofa-back", .clothes, "0100000010000"),
            ("entrance", .bag, "1111011000100"),
            ("chair", .paper, "0101010100101"),
            ("shelf", .paper, "0010001001000"),
            ("toy-box", .toy, "1000100010010"),
        ]
        let calendar = Calendar(identifier: .gregorian)
        let first = calendar.date(from: DateComponents(year: 2026, month: 12, day: 13)) ?? .distantPast
        return (0..<13).map { index in
            Night(
                date: calendar.date(byAdding: .day, value: index, to: first) ?? first,
                marks: rows.compactMap { id, kind, nights in
                    guard nights.map({ $0 == "1" })[index],
                          let spot = Room.sample.spots.first(where: { $0.id == id })
                    else { return nil }
                    return Mark(point: spot.point, kind: kind)
                }
            )
        }
    }()
}
