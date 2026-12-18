import Foundation

public enum FocusTimerPhase: String, Codable, Sendable {
    case focus
    case shortBreak

    public var duration: TimeInterval {
        switch self {
        case .focus: 25 * 60
        case .shortBreak: 5 * 60
        }
    }

    public var title: String {
        switch self {
        case .focus: "Focus"
        case .shortBreak: "Break"
        }
    }
}

@MainActor
public final class FocusTimer: ObservableObject {
    @Published public private(set) var phase: FocusTimerPhase
    @Published public private(set) var remaining: TimeInterval
    @Published public private(set) var isRunning = false

    public private(set) var endDate: Date?
    private var timer: Timer?

    public init(phase: FocusTimerPhase = .focus) {
        self.phase = phase
        self.remaining = phase.duration
    }

    public var progress: Double {
        min(1, max(0, 1 - remaining / phase.duration))
    }

    public var formattedRemaining: String {
        let seconds = max(0, Int(remaining.rounded(.down)))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    public func start() {
        guard !isRunning else { return }
        if remaining <= 0 {
            remaining = phase.duration
        }
        endDate = Date().addingTimeInterval(remaining)
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.update()
            }
        }
    }

    public func pause() {
        update()
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    public func reset() {
        timer?.invalidate()
        timer = nil
        endDate = nil
        isRunning = false
        remaining = phase.duration
    }

    public func switchPhase() {
        timer?.invalidate()
        timer = nil
        endDate = nil
        isRunning = false
        phase = phase == .focus ? .shortBreak : .focus
        remaining = phase.duration
    }

    public func restore(entry: FocusTimerEntry) {
        timer?.invalidate()
        timer = nil
        phase = entry.phase
        endDate = entry.endDate
        isRunning = entry.isRunning
        if isRunning, let endDate {
            remaining = max(0, endDate.timeIntervalSinceNow)
            if remaining == 0 {
                isRunning = false
                self.endDate = nil
            }
        } else {
            remaining = entry.remaining
        }
        if isRunning {
            start()
        }
    }

    private func update() {
        guard let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)
        if remaining == 0 {
            timer?.invalidate()
            timer = nil
            isRunning = false
        }
    }

    @MainActor deinit {
        timer?.invalidate()
    }
}
