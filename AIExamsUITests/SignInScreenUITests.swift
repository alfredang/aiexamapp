import XCTest

/// Runs signed out (fresh simulator). `-ui-testing` resets the stay-signed-in choice
/// and keeps the Face ID lock and offer out of the way.
final class SignInScreenUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testSignInScreenOffersEveryMethod() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        XCTAssertTrue(app.buttons["Email me a sign-in code"].waitForExistence(timeout: 10), "email code (OTP)")
        XCTAssertTrue(app.buttons["Sign in with Google"].exists, "Google")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Apple'")).firstMatch.exists, "Apple")
        XCTAssertTrue(app.buttons["Sign in with a password instead"].exists, "password")
    }

    func testStaySignedInDefaultsToThirtyDaysAndCanBeChanged() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let picker = app.buttons["stay-signed-in"]
        XCTAssertTrue(picker.waitForExistence(timeout: 10))
        XCTAssertTrue(picker.label.contains("30 days") || (picker.value as? String)?.contains("30 days") == true,
                      "default is 30 days, got label=\(picker.label) value=\(String(describing: picker.value))")

        picker.tap()
        for option in ["1 day", "3 days", "7 days", "30 days"] {
            XCTAssertTrue(app.buttons[option].waitForExistence(timeout: 5), "offers \(option)")
        }
        app.buttons["7 days"].tap()
        XCTAssertTrue(picker.label.contains("7 days") || (picker.value as? String)?.contains("7 days") == true)
    }
}
