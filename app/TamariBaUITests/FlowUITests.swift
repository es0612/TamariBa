import XCTest

final class FlowUITests: XCTestCase {
    private func snap(_ name: String) throws {
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/shots/\(name).png"))
    }

    func testFlow() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        app.buttons["自分の部屋に近づける"].tap()
        let sofa = app.buttons["ソファ"]
        XCTAssert(sofa.waitForExistence(timeout: 10))
        let before = sofa.frame
        let start = sofa.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 110, dy: 40)), withVelocity: .slow, thenHoldForDuration: 0.2)
        let after = sofa.frame
        print("DRAG", before, after)
        XCTAssertEqual(after.minX - before.minX, 110, accuracy: 14)
        XCTAssertEqual(after.minY - before.minY, 40, accuracy: 14)
        try snap("u1-dragged")
        app.buttons["回す"].tap()
        XCTAssertGreaterThan(sofa.frame.height, sofa.frame.width)
        app.buttons["名前を変える"].tap()
        let field = app.textFields.firstMatch
        XCTAssert(field.waitForExistence(timeout: 5))
        field.typeText("2")
        try snap("u2-rename")
        app.buttons["決める"].tap()
        XCTAssert(app.buttons["ソファ2"].waitForExistence(timeout: 5))
        app.buttons["家具を足す"].tap()
        app.buttons["たな"].tap()
        XCTAssert(app.staticTexts["たな"].waitForExistence(timeout: 5))
        try snap("u3-added")
        app.buttons["消す"].tap()
        app.buttons["保存"].tap()

        let record = app.buttons["この床を記録する"]
        XCTAssert(record.waitForExistence(timeout: 10))
        let spot = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        spot.tap()
        XCTAssert(app.staticTexts["印は1つ。印をさわると消える。"].waitForExistence(timeout: 5))
        spot.tap()
        XCTAssert(app.staticTexts["何もなければ、そのまま記録する。"].waitForExistence(timeout: 5))
        app.buttons["かばん"].tap()
        spot.tap()
        try snap("u4-marked")
        record.tap()
        XCTAssert(app.buttons["記録を直す"].waitForExistence(timeout: 5))
        app.buttons["たまり場を見る"].tap()
        XCTAssert(app.staticTexts["いちばんたまるのは"].waitForExistence(timeout: 5))
        try snap("u5-piles")

        app.buttons["ここの置き方を1つ変える"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "上にかける")).firstMatch.tap()
        try snap("v1-pick")
        app.buttons["次の夜から7晩ためす"].tap()
        let waiting = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "あと7晩で答えが出る")).firstMatch
        XCTAssert(waiting.waitForExistence(timeout: 5))
        try snap("v2-waiting")
        app.terminate()
        app.launch()
        XCTAssert(app.buttons["記録を直す"].waitForExistence(timeout: 10))
        app.buttons["たまり場を見る"].tap()
        app.buttons["ためしている置き方を見る"].tap()
        XCTAssert(waiting.waitForExistence(timeout: 5))
        app.buttons["ためすのをやめる"].tap()
        let stop = app.buttons["やめる"].firstMatch
        XCTAssert(stop.waitForExistence(timeout: 5))
        try snap("v3-confirm")
        stop.tap()
        XCTAssert(app.staticTexts["まだ、何もためしていない"].waitForExistence(timeout: 5))
        try snap("v4-none")
    }
}
