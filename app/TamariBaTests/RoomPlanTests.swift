import Foundation
import Testing
@testable import TamariBa

struct RoomPlanTests {
    private func makePlan(_ kind: Furniture.Kind, x: Double, y: Double, facing: Furniture.Facing = .down) -> RoomPlan {
        RoomPlan(furniture: [
            Furniture(id: "a", kind: kind, name: kind.label, center: RoomPoint(x: x, y: y), facing: facing),
        ])
    }

    private func spotNames(_ plan: RoomPlan) -> [String] {
        plan.room.spots.map(\.name)
    }

    // MARK: 場所の名前

    @Test func ソファの前と裏に名前がつく() throws {
        let spots = makePlan(.sofa, x: 160, y: 150).room.spots
        let front = try #require(spots.first { $0.name == "ソファの前" })
        let back = try #require(spots.first { $0.name == "ソファの裏" })
        #expect(front.point == RoomPoint(x: 160, y: 193))
        #expect(back.point == RoomPoint(x: 160, y: 113))
    }

    @Test func 壁につけたソファに裏は無い() {
        let names = spotNames(makePlan(.sofa, x: 160, y: 31))
        #expect(names.contains("ソファの前"))
        #expect(!names.contains("ソファの裏"))
    }

    @Test func 近すぎる場所は1つにまとめる() {
        var plan = makePlan(.sofa, x: 160, y: 200, facing: .up)
        plan.add(.lowTable, id: "b")
        plan.move("b", to: RoomPoint(x: 160, y: 118))
        #expect(spotNames(plan).contains("ソファの前"))
        #expect(!spotNames(plan).contains("ローテーブルのまわり"))
    }

    @Test func 家具が無くても床の9つの名前で数えられる() {
        let room = RoomPlan(furniture: []).room
        #expect(room.spots.count == 9)
        #expect(room.nearestSpot(to: RoomPoint(x: 30, y: 30))?.name == "部屋の左奥")
        #expect(room.nearestSpot(to: RoomPoint(x: 160, y: 150))?.name == "部屋のまんなか")
    }

    @Test func 家具から遠い印は家具の名前で数えない() {
        let room = makePlan(.sofa, x: 73, y: 31).room
        #expect(room.nearestSpot(to: RoomPoint(x: 280, y: 280))?.name == "部屋の右手前")
    }

    // MARK: 直しても残る印

    @Test func 図を直すと同じ印を新しい場所で数え直す() {
        let night = Night(
            day: NightDay(year: 2026, month: 12, day: 27),
            marks: [Mark(point: RoomPoint(x: 160, y: 190), kind: .toy)]
        )
        var plan = makePlan(.sofa, x: 160, y: 150)
        #expect(NightOverlay(room: plan.room, nights: [night]).top.map(\.spot.name) == ["ソファの前"])
        plan.move("a", to: RoomPoint(x: 160, y: 31))
        #expect(NightOverlay(room: plan.room, nights: [night]).top.map(\.spot.name) == ["部屋のまんなか"])
    }

    // MARK: 動かす・回す

    @Test func はみ出す所へ動かしても部屋の中に収まる() {
        var plan = makePlan(.box, x: 160, y: 150)
        plan.move("a", to: RoomPoint(x: -50, y: 100))
        #expect(plan["a"]?.center == RoomPoint(x: 27, y: 100))
    }

    @Test func 壁に向けて動かすと部屋の側へ向き直る() {
        var plan = makePlan(.shelf, x: 160, y: 100)
        plan.move("a", to: RoomPoint(x: 160, y: 400))
        #expect(plan["a"]?.facing == .up)
        #expect(spotNames(plan).contains("たなの前"))
    }

    @Test func 回すと縦横が入れかわる() {
        var plan = makePlan(.television, x: 160, y: 150)
        plan.turn("a")
        #expect(plan["a"]?.facing == .left)
        #expect(plan["a"]?.size.width == 20)

    }

    @Test func 奥の壁ぎわで回すと壁を向く向きを飛ばす() {
        var plan = makePlan(.box, x: 160, y: 27, facing: .left)
        plan.turn("a")
        #expect(plan["a"]?.facing == .right)
    }

    @Test(arguments: [
        (RoomPoint(x: 100, y: 5), Furniture.Facing.down, RoomPoint(x: 100, y: 6)),
        (RoomPoint(x: 315, y: 150), .left, RoomPoint(x: 314, y: 150)),
        (RoomPoint(x: 100, y: 300), .up, RoomPoint(x: 100, y: 306)),
        (RoomPoint(x: 4, y: 150), .right, RoomPoint(x: 6, y: 150)),
    ])
    func 入口はいちばん近い壁につく(point: RoomPoint, facing: Furniture.Facing, center: RoomPoint) {
        var plan = RoomPlan(furniture: [])
        plan.add(.entrance, id: "door")
        plan.move("door", to: point)
        #expect(plan["door"]?.facing == facing)
        #expect(plan["door"]?.center == center)
    }

    // MARK: 足す・消す・名前

    @Test func 同じ種類を足すと番号がつく() {
        var plan = RoomPlan(furniture: [])
        plan.add(.sofa)
        plan.add(.sofa)
        #expect(plan.furniture.map(\.name) == ["ソファ", "ソファ2"])
    }

    @Test func 名前を変えると場所の名前も変わり空なら種類の名前に戻る() {
        var plan = makePlan(.shelf, x: 160, y: 100)
        plan.rename("a", to: "ピアノ")
        #expect(spotNames(plan).contains("ピアノの前"))
        plan.rename("a", to: "  ")
        #expect(plan.finished.map(\.name) == ["たな"])
    }

    @Test func 消すとその場所も無くなる() {
        var plan = makePlan(.sofa, x: 160, y: 150)
        plan.remove("a")
        #expect(plan == RoomPlan(furniture: []))
    }

    @Test func はじめの図の場所() {
        #expect(Set(Room.template.spots.map(\.name)).isSuperset(of: [
            "テレビの前", "ソファの前", "ソファの裏", "入口の前", "テーブルのまわり", "本だなの前", "おもちゃ箱のまわり",
        ]))
    }
}
