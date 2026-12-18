import Foundation

public struct FocusTimerEntry: Codable, Sendable, Equatable {
    public let phase: FocusTimerPhase
    public let remaining: TimeInterval
    public let endDate: Date?
    public let isRunning: Bool

    public init(
        phase: FocusTimerPhase,
        remaining: TimeInterval,
        endDate: Date?,
        isRunning: Bool
    ) {
        self.phase = phase
        self.remaining = remaining
        self.endDate = endDate
        self.isRunning = isRunning
    }

    public var progress: Double {
        min(1, max(0, 1 - remaining / phase.duration))
    }

    public var formattedRemaining: String {
        let seconds = max(0, Int(remaining.rounded(.down)))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
