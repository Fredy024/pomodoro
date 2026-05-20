import SwiftUI
import Combine
import UserNotifications

enum TimerState {
    case idle, running, paused
}

enum TimerMode: CaseIterable {
    case focus, shortBreak, longBreak

    var label: String {
        switch self {
        case .focus: return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }

    var durationMinutes: Int {
        switch self {
        case .focus: return 25
        case .shortBreak: return 5
        case .longBreak: return 15
        }
    }
}

class TimerModel: ObservableObject {
    @Published var timerState: TimerState = .idle
    @Published var timerMode: TimerMode = .focus
    @Published var timeRemaining: Int
    @Published var completedSessions: Int = 0

    private var timer: AnyCancellable?
    private var totalSeconds: Int
    private var sessionCount: Int = 0

    init() {
        self.totalSeconds = TimerMode.focus.durationMinutes * 60
        self.timeRemaining = self.totalSeconds
    }

    var progress: Double {
        Double(timeRemaining) / Double(totalSeconds)
    }

    var modeLabel: String {
        timerMode.label
    }

    func switchMode(to mode: TimerMode) {
        guard timerState == .idle else { return }
        timerMode = mode
        totalSeconds = mode.durationMinutes * 60
        timeRemaining = totalSeconds
    }

    func toggle() {
        switch timerState {
        case .idle: start()
        case .running: pause()
        case .paused: resume()
        }
    }

    func start() {
        timerState = .running
        if timeRemaining == totalSeconds || timeRemaining == 0 {
            totalSeconds = timerMode.durationMinutes * 60
            timeRemaining = totalSeconds
        }
        startTimer()
    }

    func pause() {
        timerState = .paused
        timer?.cancel()
        timer = nil
    }

    func resume() {
        timerState = .running
        startTimer()
    }

    func reset() {
        timer?.cancel()
        timer = nil
        timerState = .idle
        totalSeconds = timerMode.durationMinutes * 60
        timeRemaining = totalSeconds
    }

    private func startTimer() {
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func tick() {
        guard timerState == .running else { return }

        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            onComplete()
        }
    }

    private func onComplete() {
        timer?.cancel()
        timer = nil

        switch timerMode {
        case .focus:
            sessionCount += 1
            completedSessions += 1

            if sessionCount % 4 == 0 {
                timerMode = .longBreak
            } else {
                timerMode = .shortBreak
            }
        case .shortBreak, .longBreak:
            timerMode = .focus
        }

        totalSeconds = timerMode.durationMinutes * 60
        timeRemaining = totalSeconds
        timerState = .running
        startTimer()
        sendNotification()
    }

    var toggleButtonLabel: String {
        switch timerState {
        case .idle: return "Start"
        case .running: return "Pause"
        case .paused: return "Resume"
        }
    }

    private func sendNotification() {
        let content = UNMutableNotificationContent()
        switch timerMode {
        case .shortBreak:
            content.title = "Time for a break!"
            content.body = "Take 5 minutes to relax."
        case .longBreak:
            content.title = "Great work!"
            content.body = "You've done 4 sessions. Take a 15-minute break."
        case .focus:
            content.title = "Break's over!"
            content.body = "Let's get back to focus."
        }
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
