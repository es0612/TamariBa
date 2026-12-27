import SwiftData
import SwiftUI
import Testing
import UIKit
@testable import TamariBa

@MainActor
struct ShotTests {
    @Test func shots() async throws {
        let container = try ModelContainer(for: NightRecord.self, RoomRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let base = Room.template.furniture
        try await shot(ContentView().modelContainer(container), "01-welcome")
        try await shot(RoomEditorView(furniture: base, hasNights: false).modelContainer(container), "02-editor")
        try await shot(RoomEditorView(furniture: base, hasNights: true, selectedID: "sofa").modelContainer(container), "03-editor-selected")
        var plan = RoomPlan(furniture: base)
        plan.move("television", to: RoomPoint(x: 20, y: 120)); plan.turn("television"); plan.turn("television"); plan.turn("television")
        plan.move("sofa", to: RoomPoint(x: 180, y: 130)); plan.turn("sofa"); plan.turn("sofa"); plan.turn("sofa")
        plan.move("rug", to: RoomPoint(x: 90, y: 130)); plan.remove("low-table")
        plan.move("table", to: RoomPoint(x: 250, y: 240)); plan.move("shelf", to: RoomPoint(x: 260, y: 20)); plan.turn("shelf")
        plan.move("entrance", to: RoomPoint(x: 0, y: 220)); plan.move("toy-box", to: RoomPoint(x: 300, y: 130))
        plan.add(.shelf, id: "piano"); plan.move("piano", to: RoomPoint(x: 100, y: 300)); plan.rename("piano", to: "ピアノ")
        try await shot(RoomEditorView(furniture: plan.finished, hasNights: true, selectedID: "piano").modelContainer(container), "04-editor-other")
        try await shot(RoomEditorView(furniture: base, hasNights: true, selectedID: "low-table").modelContainer(container), "05-editor-dark", dark: true)
        try await shot(RoomEditorView(furniture: base, hasNights: true, selectedID: "sofa").modelContainer(container), "06-editor-large", size: .accessibility2)
        try container.mainContext.saveRoom(plan.finished)
        try await shot(ContentView().modelContainer(container), "07-app")
        try await shot(PileMapView(room: Room(furniture: plan.finished), nights: .sample), "08-piles")
        try await shot(PileMapView(room: .template, nights: .sample), "09-piles-template", size: .accessibility2)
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
