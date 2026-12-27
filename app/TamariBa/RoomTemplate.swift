import Foundation

extension Room {
    /// 自分の部屋に近づけるための、はじめの図。
    static let template = Room(furniture: [
        Furniture(id: "entrance", kind: .entrance, name: "入口", center: RoomPoint(x: 261, y: 306), facing: .up),
        Furniture(id: "rug", kind: .rug, name: "ラグ", center: RoomPoint(x: 103, y: 114), facing: .down),
        Furniture(id: "television", kind: .television, name: "テレビ", center: RoomPoint(x: 97, y: 22), facing: .down),
        Furniture(id: "low-table", kind: .lowTable, name: "ローテーブル", center: RoomPoint(x: 103, y: 102), facing: .down),
        Furniture(id: "sofa", kind: .sofa, name: "ソファ", center: RoomPoint(x: 103, y: 193), facing: .up),
        Furniture(id: "table", kind: .diningTable, name: "テーブル", center: RoomPoint(x: 247, y: 88), facing: .down),
        Furniture(id: "shelf", kind: .shelf, name: "本だな", center: RoomPoint(x: 301, y: 205), facing: .left),
        Furniture(id: "toy-box", kind: .box, name: "おもちゃ箱", center: RoomPoint(x: 29, y: 262), facing: .right),
    ])
}

#if DEBUG
extension [Night] {
    /// プレビューとテストで使う、仮の13晩。
    static let sample: [Night] = {
        // 印の位置ごとに、物が残った晩を 1 で書く。左が古い夜。
        let rows: [(RoomPoint, ItemKind, String)] = [
            (RoomPoint(x: 95, y: 52), .paper, "0010010010010"),
            (RoomPoint(x: 100, y: 150), .toy, "1101111011111"),
            (RoomPoint(x: 112, y: 226), .clothes, "0100000010000"),
            (RoomPoint(x: 250, y: 270), .bag, "1111011000100"),
            (RoomPoint(x: 246, y: 142), .paper, "0101010100101"),
            (RoomPoint(x: 264, y: 206), .paper, "0010001001000"),
            (RoomPoint(x: 66, y: 264), .toy, "1000100010010"),
        ]
        return (0..<13).map { index in
            Night(
                day: NightDay(year: 2026, month: 12, day: 13 + index),
                marks: rows.compactMap { point, kind, nights in
                    nights.map { $0 == "1" }[index] ? Mark(point: point, kind: kind) : nil
                }
            )
        }
    }()
}
#endif
