import Foundation
import SwiftUI

@MainActor
final class WorkoutTimerModel: ObservableObject {
    @Published private(set) var count = 0
    @Published private(set) var remainingSeconds: TimeInterval = 12 * 60
    @Published private(set) var durationMinutes = 12
    @Published private(set) var isRunning = false

    let presets = [5, 7, 10, 12, 15, 20, 30]

    private let buzzer: BuzzerPlaying
    private let now: () -> Date
    private let schedulesTimer: Bool
    private var timer: Timer?
    private var endDate: Date?

    init(
        durationMinutes: Int = 12,
        buzzer: BuzzerPlaying = BuzzerPlayer(),
        now: @escaping () -> Date = Date.init,
        schedulesTimer: Bool = true
    ) {
        self.durationMinutes = durationMinutes
        self.remainingSeconds = TimeInterval(durationMinutes * 60)
        self.buzzer = buzzer
        self.now = now
        self.schedulesTimer = schedulesTimer
    }

    var remainingTimeText: String {
        let seconds = max(Int(ceil(remainingSeconds)), 0)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    var timerStatusText: String {
        if remainingSeconds <= 0 {
            return "Done"
        }

        return isRunning ? "Tap to pause" : "Tap to start"
    }

    func toggleTimer() {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }

    func startTimer() {
        guard remainingSeconds > 0 else {
            resetTimer()
            return
        }

        isRunning = true
        endDate = now().addingTimeInterval(remainingSeconds)
        scheduleTimer()
    }

    func pauseTimer() {
        updateRemainingSeconds()
        isRunning = false
        timer?.invalidate()
        timer = nil
        endDate = nil
    }

    func resetTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        endDate = nil
        remainingSeconds = TimeInterval(durationMinutes * 60)
    }

    func setDuration(minutes: Int) {
        guard !isRunning else { return }
        durationMinutes = minutes
        remainingSeconds = TimeInterval(minutes * 60)
    }

    func adjustDuration(by minutes: Int) {
        guard !isRunning else { return }
        let newDuration = min(max(durationMinutes + minutes, 1), 99)
        setDuration(minutes: newDuration)
    }

    func incrementCount() {
        count += 1
    }

    func resetCount() {
        count = 0
    }

    func refreshTimer() {
        tick()
    }

    private func scheduleTimer() {
        guard schedulesTimer else { return }

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }

        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func tick() {
        updateRemainingSeconds()

        if remainingSeconds <= 0 {
            isRunning = false
            timer?.invalidate()
            timer = nil
            endDate = nil
            buzzer.play()
        }
    }

    private func updateRemainingSeconds() {
        guard let endDate else { return }
        remainingSeconds = max(endDate.timeIntervalSince(now()), 0)
    }
}
