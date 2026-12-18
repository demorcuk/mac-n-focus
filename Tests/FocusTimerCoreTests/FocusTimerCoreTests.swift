import XCTest
@testable import FocusTimerCore

@MainActor
final class FocusTimerCoreTests: XCTestCase {
    func testInitialFocusDuration() {
        let timer = FocusTimer()
        XCTAssertEqual(timer.phase, .focus)
        XCTAssertEqual(timer.remaining, 25 * 60)
        XCTAssertEqual(timer.formattedRemaining, "25:00")
    }

    func testSwitchPhase() {
        let timer = FocusTimer()
        timer.switchPhase()
        XCTAssertEqual(timer.phase, .shortBreak)
        XCTAssertEqual(timer.remaining, 5 * 60)
        XCTAssertEqual(timer.formattedRemaining, "05:00")
    }

    func testResetRestoresCurrentPhase() {
        let timer = FocusTimer(phase: .shortBreak)
        timer.start()
        timer.reset()
        XCTAssertFalse(timer.isRunning)
        XCTAssertEqual(timer.remaining, 5 * 60)
    }

    func testRestoringExpiredTimerDoesNotRestartSession() {
        let timer = FocusTimer()
        let entry = FocusTimerEntry(
            phase: .focus,
            remaining: 1,
            endDate: Date(timeIntervalSinceNow: -1),
            isRunning: true
        )

        timer.restore(entry: entry)

        XCTAssertFalse(timer.isRunning)
        XCTAssertEqual(timer.remaining, 0)
    }
}
