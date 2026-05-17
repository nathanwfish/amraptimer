import XCTest
@testable import AMRAPTimer

@MainActor
final class WorkoutTimerModelTests: XCTestCase {
    func testInitialStateUsesDefaultWorkoutDuration() {
        let model = WorkoutTimerModel(schedulesTimer: false)

        XCTAssertEqual(model.count, 0)
        XCTAssertEqual(model.durationMinutes, 12)
        XCTAssertEqual(model.remainingSeconds, 720)
        XCTAssertEqual(model.remainingTimeText, "12:00")
        XCTAssertFalse(model.isRunning)
        XCTAssertEqual(model.timerStatusText, "Tap to start")
        XCTAssertEqual(model.presets, [5, 7, 10, 12, 15, 20, 30])
    }

    func testDurationCanBeSelectedAndAdjustedWhilePaused() {
        let model = WorkoutTimerModel(schedulesTimer: false)

        model.setDuration(minutes: 20)
        XCTAssertEqual(model.durationMinutes, 20)
        XCTAssertEqual(model.remainingSeconds, 1_200)
        XCTAssertEqual(model.remainingTimeText, "20:00")

        model.adjustDuration(by: -25)
        XCTAssertEqual(model.durationMinutes, 1)
        XCTAssertEqual(model.remainingSeconds, 60)

        model.adjustDuration(by: 200)
        XCTAssertEqual(model.durationMinutes, 99)
        XCTAssertEqual(model.remainingSeconds, 5_940)
    }

    func testDurationChangesAreIgnoredWhileRunning() {
        let clock = ManualClock()
        let model = WorkoutTimerModel(now: clock.now, schedulesTimer: false)

        model.startTimer()
        model.setDuration(minutes: 30)
        model.adjustDuration(by: -5)

        XCTAssertEqual(model.durationMinutes, 12)
        XCTAssertEqual(model.remainingSeconds, 720)
        XCTAssertTrue(model.isRunning)
    }

    func testToggleStartsAndPausesTimerWithUpdatedRemainingTime() {
        let clock = ManualClock()
        let model = WorkoutTimerModel(durationMinutes: 2, now: clock.now, schedulesTimer: false)

        model.toggleTimer()
        XCTAssertTrue(model.isRunning)
        XCTAssertEqual(model.timerStatusText, "Tap to pause")

        clock.advance(by: 32.4)
        model.toggleTimer()

        XCTAssertFalse(model.isRunning)
        XCTAssertEqual(model.remainingSeconds, 87.6, accuracy: 0.001)
        XCTAssertEqual(model.remainingTimeText, "01:28")
        XCTAssertEqual(model.timerStatusText, "Tap to start")
    }

    func testResetRestoresConfiguredDurationAndStopsTimer() {
        let clock = ManualClock()
        let model = WorkoutTimerModel(durationMinutes: 7, now: clock.now, schedulesTimer: false)

        model.startTimer()
        clock.advance(by: 83)
        model.refreshTimer()
        model.resetTimer()

        XCTAssertFalse(model.isRunning)
        XCTAssertEqual(model.durationMinutes, 7)
        XCTAssertEqual(model.remainingSeconds, 420)
        XCTAssertEqual(model.remainingTimeText, "07:00")
    }

    func testCountdownCompletionStopsTimerAndPlaysBuzzer() {
        let clock = ManualClock()
        let buzzer = SpyBuzzer()
        let model = WorkoutTimerModel(durationMinutes: 1, buzzer: buzzer, now: clock.now, schedulesTimer: false)

        model.startTimer()
        clock.advance(by: 60)
        model.refreshTimer()

        XCTAssertFalse(model.isRunning)
        XCTAssertEqual(model.remainingSeconds, 0)
        XCTAssertEqual(model.remainingTimeText, "00:00")
        XCTAssertEqual(model.timerStatusText, "Done")
        XCTAssertEqual(buzzer.playCallCount, 1)

        model.refreshTimer()
        XCTAssertEqual(buzzer.playCallCount, 1)
    }

    func testStartingWhenDoneResetsInsteadOfRunning() {
        let model = WorkoutTimerModel(schedulesTimer: false)

        model.setDuration(minutes: 0)
        XCTAssertEqual(model.remainingSeconds, 0)

        model.startTimer()

        XCTAssertFalse(model.isRunning)
        XCTAssertEqual(model.remainingSeconds, 0)
        XCTAssertEqual(model.timerStatusText, "Done")
    }

    func testCounterCanIncrementAndReset() {
        let model = WorkoutTimerModel(schedulesTimer: false)

        model.incrementCount()
        model.incrementCount()
        model.incrementCount()
        XCTAssertEqual(model.count, 3)

        model.resetCount()
        XCTAssertEqual(model.count, 0)
    }
}

private final class ManualClock {
    private var date = Date(timeIntervalSinceReferenceDate: 0)

    func now() -> Date {
        date
    }

    func advance(by seconds: TimeInterval) {
        date = date.addingTimeInterval(seconds)
    }
}

private final class SpyBuzzer: BuzzerPlaying {
    private(set) var playCallCount = 0

    func play() {
        playCallCount += 1
    }
}
