import SwiftData
import SwiftUI
import Testing
import UIKit
@testable import TamariBa

@MainActor
struct ShotTests {
    private func trial(_ spot: String, _ fix: Fix, from day: Int) -> TrialView {
        TrialView(
            trial: Trial(spotID: spot, fix: fix, firstNight: NightDay(year: 2026, month: 12, day: day), furniture: Room.template.furniture),
            nights: .sample, onEnd: { _ in }, onRetry: {}
        )
    }

    @Test func shots() async throws {
        let sofa = Room.template.spots.first { $0.id == "sofa-front" }!
        try await shot(PileMapView(room: .template, nights: .sample, keptFixes: ["sofa-front": .moveBox]), "01-piles")
        try await shot(PileMapView(room: .template, nights: .sample, hasTrial: true), "02-piles-trial")
        try await shot(FixPickerView(spot: sofa, room: .template, nights: .sample) {}, "03-pick")
        try await shot(trial("sofa-front", .moveBox, from: 22), "04-waiting")
        try await shot(trial("entrance-front", .hang, from: 19), "05-fewer")
        try await shot(trial("sofa-front", .shelf, from: 19), "06-same")
        try await shot(trial("entrance-front", .hang, from: 19), "07-fewer-dark", dark: true)
        try await shot(trial("sofa-front", .halve, from: 19), "08-large", size: .accessibility2)
        try await shot(FixPickerView(spot: sofa, room: .template, nights: .sample) {}, "09-pick-large", size: .accessibility2)
        try await shot(NoTrialView {}, "10-none")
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
