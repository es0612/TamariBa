import Foundation
import SwiftData
import Testing
@testable import TamariBa

@MainActor
struct NightRecordTests {
    private let day = NightDay(year: 2026, month: 12, day: 27)
    private let toy = Mark(point: RoomPoint(x: 80.5, y: 90), kind: .toy)
    private let paper = Mark(point: RoomPoint(x: 200, y: 120), kind: .paper)

    private func nights(in context: ModelContext) throws -> [Night] {
        try context.fetch(FetchDescriptor<NightRecord>(sortBy: [SortDescriptor(\.dayID)])).compactMap(\.night)
    }

    @Test func 同じ夜に記録し直すと1つのまま書きかわる() throws {
        let container = try ModelContainer(
            for: NightRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        try context.record([toy], on: day)
        try context.record([toy, paper], on: day)
        #expect(try nights(in: context) == [Night(day: day, marks: [toy, paper])])
    }

    @Test func 閉じて開き直しても残り何も無い夜も記録として残る() throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let configuration = ModelConfiguration(url: folder.appending(path: "nights.store"))
        let next = NightDay(year: 2026, month: 12, day: 28)

        do {
            let container = try ModelContainer(for: NightRecord.self, configurations: configuration)
            try container.mainContext.record([toy, paper], on: day)
            try container.mainContext.record([], on: next)
        }

        let reopened = try ModelContainer(for: NightRecord.self, configurations: configuration)
        #expect(try nights(in: reopened.mainContext) == [
            Night(day: day, marks: [toy, paper]), Night(day: next, marks: []),
        ])
    }

    @Test func 部屋の図は1つだけ残り夜の記録は変わらない() throws {
        let container = try ModelContainer(
            for: NightRecord.self, RoomRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        try context.record([toy], on: day)
        try context.saveRoom(Room.template.furniture)
        var plan = RoomPlan(furniture: Room.template.furniture)
        plan.turn("table")
        try context.saveRoom(plan.finished)
        #expect(try context.fetch(FetchDescriptor<RoomRecord>()).map(\.furniture) == [plan.finished])
        #expect(try nights(in: context) == [Night(day: day, marks: [toy])])
    }
}
