import Foundation
import Testing
@testable import TamariBa

struct NightDayTests {
    private let tokyo = TimeZone(identifier: "Asia/Tokyo")!

    @Test(arguments: [
        ("2026-12-27T21:40:00+09:00", "2026-12-27"),
        ("2026-12-28T00:30:00+09:00", "2026-12-27"),
        ("2026-12-28T11:59:00+09:00", "2026-12-27"),
        ("2026-12-28T12:00:00+09:00", "2026-12-28"),
        ("2027-01-01T01:00:00+09:00", "2026-12-31"),
    ])
    func 昼の12時までは前の夜になる(time: String, id: String) throws {
        let date = try Date(time, strategy: .iso8601)
        #expect(NightDay(containing: date, timeZone: tokyo).id == id)
    }

    @Test func 保存の形から元に戻せる() {
        let day = NightDay(year: 2026, month: 3, day: 5)
        #expect(day.id == "2026-03-05")
        #expect(NightDay(id: day.id) == day)
        #expect(NightDay(id: "こわれた値") == nil)
    }

    @Test func 年をまたいでも古い順に並ぶ() {
        #expect(NightDay(year: 2026, month: 12, day: 31) < NightDay(year: 2027, month: 1, day: 1))
    }
}
