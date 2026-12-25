import SwiftUI
import Testing
import UIKit
@testable import TamariBa

@MainActor
struct ShotTests {
    @Test func shots() async throws {
        let all = [Night].sample
        try await shot(PileMapView(room: .sample, nights: all), "01-top")
        try await shot(PileMapView(room: .sample, nights: all, selectedID: "shelf"), "02-selected")
        try await shot(PileMapView(room: .sample, nights: Array(all.prefix(3))), "03-three-nights")
        try await shot(PileMapView(room: .sample, nights: []), "04-empty")
        try await shot(PileMapView(room: .sample, nights: all.map { Night(date: $0.date, marks: []) }), "05-clear")
        try await shot(PileMapView(room: .sample, nights: all), "06-dark", dark: true)
        try await shot(PileMapView(room: .sample, nights: all, selectedID: "toy-box"), "07-large", size: .accessibility2)
        try await shot(PileMapView(room: .sample, nights: Array(all.prefix(1))), "08-tie")
        try await shot(PileMapView(room: .sample, nights: all).frame(width: 320, height: 568), "09-small")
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
