import XCTest
@testable import TamaDeskCore

final class PomodoroDetectorTests: XCTestCase {
    func testDetectsPomodoroAfter25MinActiveAndBreak() {
        var detector = PomodoroDetector()
        let now = Date()
        // Simulate 25 min of activity (reports every 30s)
        for i in 0..<50 {
            let time = now.addingTimeInterval(Double(i) * 30)
            detector.recordActivity(at: time)
        }
        // Then 5 min idle
        let breakStart = now.addingTimeInterval(25 * 60)
        let result = detector.checkForPomodoro(idleSince: breakStart, now: breakStart.addingTimeInterval(5 * 60))
        XCTAssertTrue(result)
    }

    func testNoPomodoroIfActivityTooShort() {
        var detector = PomodoroDetector()
        let now = Date()
        // Only 10 min of activity
        for i in 0..<20 {
            let time = now.addingTimeInterval(Double(i) * 30)
            detector.recordActivity(at: time)
        }
        let breakStart = now.addingTimeInterval(10 * 60)
        let result = detector.checkForPomodoro(idleSince: breakStart, now: breakStart.addingTimeInterval(5 * 60))
        XCTAssertFalse(result)
    }

    func testNoPomodoroIfBreakTooShort() {
        var detector = PomodoroDetector()
        let now = Date()
        for i in 0..<50 {
            let time = now.addingTimeInterval(Double(i) * 30)
            detector.recordActivity(at: time)
        }
        let breakStart = now.addingTimeInterval(25 * 60)
        // Only 2 min break — not enough
        let result = detector.checkForPomodoro(idleSince: breakStart, now: breakStart.addingTimeInterval(2 * 60))
        XCTAssertFalse(result)
    }

    func testResetsAfterDetection() {
        var detector = PomodoroDetector()
        let now = Date()
        for i in 0..<50 {
            detector.recordActivity(at: now.addingTimeInterval(Double(i) * 30))
        }
        let breakStart = now.addingTimeInterval(25 * 60)
        let first = detector.checkForPomodoro(idleSince: breakStart, now: breakStart.addingTimeInterval(5 * 60))
        XCTAssertTrue(first)
        // Second check without new activity — should not detect again
        let second = detector.checkForPomodoro(idleSince: breakStart, now: breakStart.addingTimeInterval(6 * 60))
        XCTAssertFalse(second)
    }
}
