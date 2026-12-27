import Foundation
import SwiftData

/// 端末に保存する、1晩の記録。
@Model
final class NightRecord {
    /// `NightDay.id`。1晩の記録は1つだけ。
    @Attribute(.unique) var dayID: String
    var marks: [Mark]

    init(day: NightDay, marks: [Mark]) {
        dayID = day.id
        self.marks = marks
    }

    var night: Night? {
        NightDay(id: dayID).map { Night(day: $0, marks: marks) }
    }
}

extension ModelContext {
    /// その夜の記録を残す。もうあれば書きかえる。
    func record(_ marks: [Mark], on day: NightDay) throws {
        let id = day.id
        if let existing = try fetch(FetchDescriptor<NightRecord>(predicate: #Predicate<NightRecord> { $0.dayID == id })).first {
            existing.marks = marks
        } else {
            insert(NightRecord(day: day, marks: marks))
        }
        do {
            try save()
        } catch {
            // 保存できていないのに、記録したように見せない。
            rollback()
            throw error
        }
    }
}
