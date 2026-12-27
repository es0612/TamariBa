import Foundation
import SwiftData

/// 端末に保存する、自分の部屋の図。いまは1つだけ。
@Model
final class RoomRecord {
    var furniture: [Furniture]

    init(furniture: [Furniture]) {
        self.furniture = furniture
    }
}

extension ModelContext {
    /// 部屋の図を残す。もうあれば書きかえる。夜の記録には触らない。
    func saveRoom(_ furniture: [Furniture]) throws {
        if let existing = try fetch(FetchDescriptor<RoomRecord>()).first {
            existing.furniture = furniture
        } else {
            insert(RoomRecord(furniture: furniture))
        }
        try saveOrRollback()
    }

    /// 保存できていないのに、できたように見せない。
    func saveOrRollback() throws {
        do {
            try save()
        } catch {
            rollback()
            throw error
        }
    }
}
