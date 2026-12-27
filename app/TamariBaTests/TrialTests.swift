import Foundation
import SwiftData
import Testing
@testable import TamariBa

@MainActor
struct TrialTests {
    private let furniture = [
        Furniture(id: "sofa", kind: .sofa, name: "ソファ", center: RoomPoint(x: 160, y: 150), facing: .down),
    ]

    private func day(_ day: Int) -> NightDay { NightDay(year: 2026, month: 12, day: day) }

    /// 日ごとに、ソファの前に残ったか。
    private func nights(from first: Int, _ left: String) -> [Night] {
        left.enumerated().map { index, mark in
            Night(day: day(first + index), marks: mark == "1" ? [Mark(point: RoomPoint(x: 160, y: 193), kind: .toy)] : [])
        }
    }

    private func trial(from first: Int) -> Trial {
        Trial(spotID: "sofa-front", fix: .hang, firstNight: day(first), furniture: furniture)
    }

    // MARK: 数え始める夜

    @Test func 今夜をまだ記録していなければ今夜から数える() {
        #expect(Trial.firstNight(today: day(10), nights: nights(from: 8, "11")) == day(10))
    }

    @Test func 今夜をもう記録していたら次の夜から数える() {
        #expect(Trial.firstNight(today: day(31), nights: nights(from: 30, "11")) == NightDay(year: 2027, month: 1, day: 1))
    }

    // MARK: 前と後

    @Test func 前は直近の7晩まで後は始めてからの7晩まで() {
        let result = trial(from: 10).comparison(of: nights(from: 1, "001111111" + "00000001"))
        #expect(result.before == [true, true, true, true, true, true, true])
        #expect(result.after == [false, false, false, false, false, false, false])
    }

    @Test func 記録しなかった夜は数えない() {
        let result = trial(from: 10).comparison(of: nights(from: 5, "11") + nights(from: 12, "0") + nights(from: 20, "1"))
        #expect(result.before == [true, true])
        #expect(result.after == [false, true])
        #expect(result.answer == .waiting(5))
    }

    @Test func 途中で図を直しても始めたときの図で数える() {
        // 図は記録に写してあるので、いまの部屋には左右されない。ソファから遠い印は数えない。
        let far = Night(day: day(11), marks: [Mark(point: RoomPoint(x: 30, y: 280), kind: .toy)])
        #expect(trial(from: 10).comparison(of: [far]).after == [false])
        #expect(trial(from: 10).spot?.name == "ソファの前")
    }

    // MARK: 答え

    @Test(arguments: [
        ("1111111", "1111100", Comparison.Answer.fewer),   // 100% → 71%
        ("1111111", "1111110", .same),                     // 100% → 86%
        ("1111000", "1100000", .fewer),
        ("1000000", "1110000", .more),
        ("1000000", "1100000", .same),
        ("1100", "1000000", .fewer),                       // 50% → 14%
        ("1000", "0000000", .fewer),                       // ちょうど25ポイント
        ("1111111", "000000", .waiting(1)),
        ("", "0000000", .same),
    ])
    func 残った晩の割合が25ポイント動いたら答えが変わる(before: String, after: String, answer: Comparison.Answer) {
        let result = Comparison(before: before.map { $0 == "1" }, after: after.map { $0 == "1" })
        #expect(result.answer == answer)
    }

    // MARK: 保存

    @Test func ためせるのは1つだけで終われば次を始められる() throws {
        let container = try ModelContainer(
            for: TrialRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        #expect(try context.start(trial(from: 10)))
        #expect(try !context.start(trial(from: 12)))

        let record = try #require(try context.fetch(FetchDescriptor<TrialRecord>()).active)
        #expect(record.trial == trial(from: 10))
        try context.end(record, as: .kept)

        let all = try context.fetch(FetchDescriptor<TrialRecord>())
        #expect(all.active == nil)
        #expect(all.keptFixes == ["sofa-front": .hang])
        #expect(try context.start(trial(from: 20)))
    }
}
