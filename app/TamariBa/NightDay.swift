import Foundation

/// どの夜の記録か。昼の12時から次の昼の12時までを、1つの夜とする。
/// 日付が変わったあとの深夜も、翌朝に気づいてつけた分も、前の夜になる。
struct NightDay: Hashable, Comparable, Sendable {
    private static let boundaryHour = 12

    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(containing date: Date, timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let isBeforeBoundary = calendar.component(.hour, from: date) < Self.boundaryHour
        let evening = isBeforeBoundary ? calendar.date(byAdding: .day, value: -1, to: date) ?? date : date
        let parts = calendar.dateComponents([.year, .month, .day], from: evening)
        self.init(year: parts.year ?? 0, month: parts.month ?? 0, day: parts.day ?? 0)
    }

    /// 保存に使う「2026-12-27」の形。時差のある場所へ動いても、記録した夜がずれない。
    init?(id: String) {
        let parts = id.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    var id: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    var label: String {
        "\(month)月\(day)日の夜"
    }

    var next: NightDay {
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day + 1, hour: 12)) ?? .distantPast
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return NightDay(year: parts.year ?? year, month: parts.month ?? month, day: parts.day ?? day)
    }

    static func < (lhs: NightDay, rhs: NightDay) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
}
