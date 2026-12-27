import SwiftData
import SwiftUI
import Testing
import UIKit
@testable import TamariBa

@MainActor
struct ShotTests {
    private let day = NightDay(year: 2026, month: 12, day: 27)
    private let marks = [
        Mark(point: RoomPoint(x: 88, y: 146), kind: .toy), Mark(point: RoomPoint(x: 206, y: 256), kind: .bag),
        Mark(point: RoomPoint(x: 246, y: 142), kind: .clothes), Mark(point: RoomPoint(x: 264, y: 200), kind: .paper),
    ]

    private func draftView(_ marks: [Mark], revising: Bool = false) -> some View {
        FloorDraftView(room: .sample, day: day, draft: .constant(NightDraft(marks: marks)), onRecord: {}, onCancel: revising ? {} : nil)
    }

    @Test func shots() async throws {
        let container = try ModelContainer(for: NightRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        try await shot(ContentView().modelContainer(container), "01-app-first")
        try await shot(draftView(marks), "02-draft")
        try await shot(draftView(marks, revising: true), "03-revising")
        try await shot(draftView(marks), "04-draft-dark", dark: true)
        try await shot(draftView(marks), "05-draft-large", size: .accessibility2)
        try await shot(draftView(marks).frame(width: 320, height: 568), "06-draft-small")
        try container.mainContext.record(Array(marks.prefix(2)), on: NightDay(containing: .now))
        try await shot(ContentView().modelContainer(container), "07-app-recorded")
        try await shot(FloorRecordedView(room: .sample, night: Night(day: day, marks: marks), onShowPiles: {}, onRevise: {}), "08-recorded-many")
        try await shot(FloorRecordedView(room: .sample, night: Night(day: day, marks: []), onShowPiles: {}, onRevise: {}), "09-recorded-none")
    }

    private func shot(_ view: some View, _ name: String, dark: Bool = false, size: DynamicTypeSize = .large) async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = dark ? .dark : .light
        window.rootViewController = UIHostingController(rootView: view.dynamicTypeSize(size))
        window.makeKeyAndVisible()
        try await Task.sleep(for: .seconds(1))
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        try #require(image.pngData()).write(to: URL(fileURLWithPath: "/tmp/shots/\(name).png"))
    }
}
