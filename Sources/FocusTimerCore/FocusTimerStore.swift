import Foundation

public enum FocusTimerStore {
    public static let appGroup = "group.com.example.MacNFocus"

    public static func save(
        phase: FocusTimerPhase,
        remaining: TimeInterval,
        endDate: Date?,
        isRunning: Bool
    ) {
        let entry = FocusTimerEntry(
            phase: phase,
            remaining: remaining,
            endDate: endDate,
            isRunning: isRunning
        )
        guard
            let data = try? JSONEncoder().encode(entry),
            let defaults = UserDefaults(suiteName: appGroup)
        else {
            return
        }
        defaults.set(data, forKey: "focusTimerEntry")
    }

    public static func load() -> FocusTimerEntry {
        guard
            let defaults = UserDefaults(suiteName: appGroup),
            let data = defaults.data(forKey: "focusTimerEntry"),
            let entry = try? JSONDecoder().decode(FocusTimerEntry.self, from: data)
        else {
            return FocusTimerEntry(
                phase: .focus,
                remaining: FocusTimerPhase.focus.duration,
                endDate: nil,
                isRunning: false
            )
        }
        return entry
    }
}
