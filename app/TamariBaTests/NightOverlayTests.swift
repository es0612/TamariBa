import Foundation
import Testing
@testable import TamariBa

struct NightOverlayTests {
    private let room = Room(width: 100, height: 100, furniture: [], spots: [
        Spot(id: "sofa", name: "ソファの前", point: RoomPoint(x: 20, y: 20)),
        Spot(id: "shelf", name: "本だなの前", point: RoomPoint(x: 80, y: 20)),
        Spot(id: "door", name: "入口の横", point: RoomPoint(x: 50, y: 90)),
    ])

    private let sofa = RoomPoint(x: 24, y: 17)
    private let shelf = RoomPoint(x: 71, y: 30)

    private func night(_ day: Int, _ marks: (RoomPoint, ItemKind)...) -> Night {
        Night(
            date: Date(timeIntervalSinceReferenceDate: Double(day) * 86_400),
            marks: marks.map { Mark(point: $0.0, kind: $0.1) }
        )
    }

    private func pile(_ id: Spot.ID, in overlay: NightOverlay) -> NightOverlay.Pile? {
        overlay.piles.first { $0.id == id }
    }

    // MARK: 場所

    @Test func 印はいちばん近い場所に数える() {
        #expect(room.nearestSpot(to: sofa)?.id == "sofa")
        #expect(room.nearestSpot(to: shelf)?.id == "shelf")
        #expect(room.nearestSpot(to: RoomPoint(x: 50, y: 70))?.id == "door")
    }

    // MARK: 晩の数

    @Test func 同じ場所に1晩で2つ残っても1晩と数える() {
        let overlay = NightOverlay(room: room, nights: [night(1, (sofa, .toy), (sofa, .paper))])
        #expect(pile("sofa", in: overlay)?.count == 1)
    }

    @Test func 直近の7晩だけを重ねる() {
        var nights = [night(1, (shelf, .paper)), night(2, (sofa, .toy))]
        nights += (3...8).map { night($0) }
        let overlay = NightOverlay(room: room, nights: nights)
        #expect(overlay.nightCount == 7)
        #expect(overlay.piles.map(\.id) == ["sofa"])
        #expect(pile("sofa", in: overlay)?.nights == [true, false, false, false, false, false, false])
    }

    @Test func 渡した順ではなく古い夜から並べる() {
        let overlay = NightOverlay(room: room, nights: [night(3), night(1, (sofa, .toy)), night(2)])
        #expect(pile("sofa", in: overlay)?.nights == [true, false, false])
    }

    @Test func 記録が7晩に満たなければある分だけを数える() {
        // 2日目は記録していない。残らなかった夜として足さない。
        let overlay = NightOverlay(room: room, nights: [night(1, (sofa, .toy)), night(3, (sofa, .toy)), night(4)])
        #expect(overlay.nightCount == 3)
        #expect(pile("sofa", in: overlay)?.nights == [true, true, false])
    }

    // MARK: 1番

    @Test func 晩の数が多い順に並べる() {
        let overlay = NightOverlay(room: room, nights: [
            night(1, (sofa, .toy), (shelf, .paper)), night(2, (shelf, .paper)),
        ])
        #expect(overlay.piles.map(\.id) == ["shelf", "sofa"])
        #expect(overlay.top.map(\.id) == ["shelf"])
    }

    @Test func 同じ晩の数なら1番は両方() {
        let overlay = NightOverlay(room: room, nights: [night(1, (shelf, .paper)), night(2, (sofa, .toy))])
        #expect(overlay.top.map(\.id) == ["sofa", "shelf"])
    }

    @Test func 記録が無いときと何も残らなかったときを分ける() {
        let empty = NightOverlay(room: room, nights: [])
        #expect(empty.nightCount == 0)
        #expect(empty.top.isEmpty)

        let clear = NightOverlay(room: room, nights: [night(1), night(2)])
        #expect(clear.nightCount == 2)
        #expect(clear.piles.isEmpty)
    }

    // MARK: 多かった物

    @Test func いちばん多かった物を出す() {
        let overlay = NightOverlay(room: room, nights: [
            night(1, (sofa, .toy)), night(2, (sofa, .toy)), night(3, (sofa, .clothes)),
        ])
        #expect(pile("sofa", in: overlay)?.mostKind == .toy)
    }

    @Test func 多かった物が並んだら新しい夜のほうを出す() {
        let overlay = NightOverlay(room: room, nights: [night(1, (sofa, .toy)), night(2, (sofa, .clothes))])
        #expect(pile("sofa", in: overlay)?.mostKind == .clothes)
    }

    // MARK: 仮のデータ

    @Test func 仮の記録ではソファの前が6晩で1番になる() {
        let overlay = NightOverlay(room: .sample, nights: .sample)
        #expect(overlay.top.map(\.spot.name) == ["ソファの前"])
        #expect(overlay.top.first?.count == 6)
        #expect(overlay.piles.count == 7)
    }
}
