import Foundation
import Testing
@testable import TamariBa

struct NightDraftTests {
    private let room = Room(width: 300, height: 300, furniture: [], spots: [
        Spot(id: "sofa", name: "ソファの前", point: RoomPoint(x: 60, y: 60)),
        Spot(id: "shelf", name: "本だなの前", point: RoomPoint(x: 240, y: 60)),
        Spot(id: "door", name: "入口の横", point: RoomPoint(x: 150, y: 260)),
    ])

    @Test func さわった所に選んだ物の印がつく() {
        var draft = NightDraft()
        draft.touch(RoomPoint(x: 80, y: 90), kind: .bag, in: room)
        #expect(draft.marks == [Mark(point: RoomPoint(x: 80, y: 90), kind: .bag)])
    }

    @Test func 印をさわると消え少し離れた所なら増える() {
        var draft = NightDraft()
        draft.touch(RoomPoint(x: 80, y: 90), kind: .toy, in: room)
        draft.touch(RoomPoint(x: 110, y: 90), kind: .toy, in: room)
        #expect(draft.marks.count == 2)
        draft.touch(RoomPoint(x: 72, y: 95), kind: .clothes, in: room)
        #expect(draft.marks.map(\.point.x) == [110])
    }

    @Test func 壁ぎわをさわっても印は部屋の中に入る() {
        var draft = NightDraft()
        draft.touch(RoomPoint(x: 2, y: 299), kind: .toy, in: room)
        #expect(draft.marks.first?.point == RoomPoint(x: 30, y: 270))
    }

    @Test func 場所の名前でもつけ外しできる() {
        var draft = NightDraft()
        let sofa = room.spots[0]
        draft.touch(RoomPoint(x: 240, y: 90), kind: .paper, in: room)
        draft.toggle(sofa, kind: .toy, in: room)
        #expect(draft.kinds(at: sofa, in: room) == [.toy])
        draft.toggle(sofa, kind: .toy, in: room)
        #expect(draft.kinds(at: sofa, in: room).isEmpty)
        #expect(draft.kinds(at: room.spots[1], in: room) == [.paper])
    }

    @Test(arguments: [
        ([], "床に何も残らなかった"),
        ([0, 0], "ソファの前に残った"),
        ([1, 0], "ソファの前と、本だなの前に残った"),
        ([0, 1, 2], "ソファの前など、3か所に残った"),
    ] as [([Int], String)])
    func 残った場所の一文(spots: [Int], text: String) {
        let marks = spots.map { Mark(point: room.spots[$0].point, kind: .toy) }
        #expect(Night(day: NightDay(year: 2026, month: 12, day: 27), marks: marks).summary(in: room) == text)
    }
}
