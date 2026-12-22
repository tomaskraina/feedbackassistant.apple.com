import XCTest

final class SearchScopeBarFoldTests: XCTestCase {
    override func tearDown() async throws {
        await MainActor.run {
            XCUIDevice.shared.hinge?.angle = .pi
            XCUIDevice.shared.orientation = .portrait
        }
    }

    @MainActor
    func testFoldDuringSearch() throws {
        try checkSearchTransition(from: .pi, to: 0)
    }

    @MainActor
    func testUnfoldDuringSearch() throws {
        try checkSearchTransition(from: 0, to: .pi)
    }

    @MainActor
    private func checkSearchTransition(from initialAngle: CGFloat, to finalAngle: CGFloat) throws {
        continueAfterFailure = false
        let hinge = try XCTUnwrap(XCUIDevice.shared.hinge, "Run on an iPhone Duo simulator")
        hinge.angle = initialAngle
        XCUIDevice.shared.orientation = .portrait

        let app = XCUIApplication()
        app.launch()

        let searchField = app.searchFields.firstMatch
        let searchButton = app.buttons["Search"].firstMatch
        if searchButton.isHittable {
            searchButton.tap()
        }
        XCTAssertTrue(searchField.waitForExistence(timeout: 5), "Search field is missing")
        if !app.keyboards.firstMatch.exists {
            searchField.tap()
        }
        searchField.typeText("Plan")

        let window = app.windows.firstMatch
        let initialWidth = window.frame.width
        XCTAssertGreaterThan(initialWidth, 0)
        _ = app.buttons["All"].firstMatch.waitForExistence(timeout: 5)
        attachState(of: app, named: "Before", angle: hinge.angle)
        XCTAssertEqual(hinge.angle, initialAngle, accuracy: 0.01)
        assertSearchIsVisible(in: app)

        hinge.angle = finalAngle
        let changedDisplay = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            let width = window.frame.width
            return finalAngle == 0 ? width > 0 && width < initialWidth : width > initialWidth
        }, object: nil)
        let transition = XCTWaiter.wait(for: [changedDisplay], timeout: 10)
        Thread.sleep(forTimeInterval: 0.5)
        attachState(of: app, named: "After", angle: hinge.angle)
        XCTAssertEqual(transition, .completed, "The app window did not move to the other display")
        XCTAssertEqual(hinge.angle, finalAngle, accuracy: 0.01)

        continueAfterFailure = true
        assertSearchIsVisible(in: app)
    }

    @MainActor
    private func assertSearchIsVisible(in app: XCUIApplication) {
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.isHittable, "The search field should be visible and tappable")
        XCTAssertEqual(searchField.value as? String, "Plan", "The search field should retain the query")
        XCTAssertTrue(app.staticTexts["Project Plan"].isHittable, "The matching document should remain visible")
        XCTAssertFalse(app.staticTexts["Meeting Notes"].exists, "The list should remain filtered")

        let unavailableScopes = ["All", "Shared", "Recents", "Personal"].filter {
            !app.buttons[$0].firstMatch.isHittable
        }
        XCTAssertEqual(unavailableScopes, [], "All four search scope buttons should be visible and tappable")
    }

    @MainActor
    private func attachState(of app: XCUIApplication, named name: String, angle: CGFloat) {
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "\(name) screenshot"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let tree = XCTAttachment(string: "Hinge angle: \(angle) rad\n\(app.debugDescription)")
        tree.name = "\(name) accessibility tree"
        tree.lifetime = .keepAlways
        add(tree)
    }
}
