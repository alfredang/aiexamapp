import XCTest
@testable import AIExams

final class SessionPolicyTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_790_000_000)
    private let day: TimeInterval = 86_400

    func testChoicesAreOneThreeSevenThirtyDaysWithThirtyAsDefault() {
        XCTAssertEqual(SessionLength.allCases.map(\.rawValue), [1, 3, 7, 30])
        XCTAssertEqual(SessionLength.allCases.map(\.label), ["1 day", "3 days", "7 days", "30 days"])
        XCTAssertEqual(SessionLength.default, .thirtyDays)
    }

    func testUnknownStoredValueFallsBackToDefault() {
        XCTAssertNil(SessionLength(rawValue: 0)) // UserDefaults.integer for a missing key
        XCTAssertNil(SessionLength(rawValue: 14))
    }

    func testExpiryIsStartPlusChosenDays() {
        let utc = Calendar(identifier: .gregorian).withTimeZone("UTC")
        for length in SessionLength.allCases {
            XCTAssertEqual(SessionPolicy.expiry(start: start, length: length, calendar: utc),
                           start.addingTimeInterval(Double(length.rawValue) * day))
        }
    }

    func testSessionIsValidUntilExpiryThenExpired() {
        XCTAssertFalse(SessionPolicy.isExpired(start: start, length: .oneDay, now: start))
        XCTAssertFalse(SessionPolicy.isExpired(start: start, length: .oneDay, now: start.addingTimeInterval(day - 60)))
        XCTAssertTrue(SessionPolicy.isExpired(start: start, length: .oneDay, now: start.addingTimeInterval(day + 60)))
        XCTAssertFalse(SessionPolicy.isExpired(start: start, length: .thirtyDays, now: start.addingTimeInterval(29 * day)))
        XCTAssertTrue(SessionPolicy.isExpired(start: start, length: .sevenDays, now: start.addingTimeInterval(8 * day)))
    }

    func testRelocksOnlyAfterThirtySecondsInBackground() {
        XCTAssertFalse(SessionPolicy.shouldRelock(backgroundedAt: start, now: start.addingTimeInterval(5)))
        XCTAssertFalse(SessionPolicy.shouldRelock(backgroundedAt: start, now: start.addingTimeInterval(29.9)))
        XCTAssertTrue(SessionPolicy.shouldRelock(backgroundedAt: start, now: start.addingTimeInterval(30)))
        XCTAssertTrue(SessionPolicy.shouldRelock(backgroundedAt: start, now: start.addingTimeInterval(3600)))
    }
}

private extension Calendar {
    func withTimeZone(_ id: String) -> Calendar {
        var c = self
        c.timeZone = TimeZone(identifier: id)!
        return c
    }
}
