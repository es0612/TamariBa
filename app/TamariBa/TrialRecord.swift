import Foundation
import SwiftData

/// 端末に保存する、ためした置き方。
@Model
final class TrialRecord {
    /// どう終わったか。名前は保存に使うので変えない。
    enum Ending: String, Codable, Sendable {
        /// この置き方を残した。
        case kept
        /// 元に戻した、または途中でやめた。
        case reverted
    }

    var spotID: String
    var fix: Fix
    var firstNightID: String
    var furniture: [Furniture]
    /// `Ending` の名前。ためしている途中なら無い。
    var endingID: String?

    init(_ trial: Trial) {
        spotID = trial.spotID
        fix = trial.fix
        firstNightID = trial.firstNight.id
        furniture = trial.furniture
    }

    var ending: Ending? { endingID.flatMap(Ending.init) }

    var trial: Trial? {
        NightDay(id: firstNightID).map {
            Trial(spotID: spotID, fix: fix, firstNight: $0, furniture: furniture)
        }
    }
}

extension [TrialRecord] {
    /// ためしている途中のもの。
    var active: TrialRecord? { first { $0.endingID == nil } }

    /// 場所ごとに、いちばん新しく残した置き方。
    var keptFixes: [Spot.ID: Fix] {
        filter { $0.ending == .kept }
            .sorted { $0.firstNightID < $1.firstNightID }
            .reduce(into: [:]) { $0[$1.spotID] = $1.fix }
    }
}

extension ModelContext {
    /// ためし始める。途中のものがあれば何もしない。
    @discardableResult
    func start(_ trial: Trial) throws -> Bool {
        guard try fetch(FetchDescriptor<TrialRecord>()).active == nil else { return false }
        insert(TrialRecord(trial))
        try saveOrRollback()
        return true
    }

    func end(_ record: TrialRecord, as ending: TrialRecord.Ending) throws {
        record.endingID = ending.rawValue
        try saveOrRollback()
    }
}
