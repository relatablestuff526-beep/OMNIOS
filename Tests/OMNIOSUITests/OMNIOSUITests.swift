import XCTest

final class OMNIOSUITests: XCTestCase {
    func testLaunchAndPrimaryTabNavigation() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["OMNIOS // COMMAND CORE"].waitForExistence(timeout: 5))

        for tab in ["Divisions", "Workspace", "Activity", "Settings", "Command"] {
            let button = app.buttons[tab]
            XCTAssertTrue(button.exists, "Missing primary tab: \(tab)")
            button.tap()
        }
    }

    func testCommandPaletteOpensAndSearches() throws {
        let app = XCUIApplication()
        app.launch()

        let searchTrigger = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Search 68 divisions'")).firstMatch
        if searchTrigger.waitForExistence(timeout: 5) {
            searchTrigger.tap()
            XCTAssertTrue(app.navigationBars["Command Palette"].waitForExistence(timeout: 4))
        }
    }
}
