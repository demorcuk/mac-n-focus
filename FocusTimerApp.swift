import SwiftUI
import WidgetKit

@main
struct FocusTimerApp: App {
    @StateObject private var timer: FocusTimer

    init() {
        let entry = FocusTimerStore.load()
        let timer = FocusTimer(phase: entry.phase)
        timer.restore(entry: entry)
        _timer = StateObject(wrappedValue: timer)
    }

    var body: some Scene {
        WindowGroup {
            FocusTimerView(timer: timer)
        }
        .defaultSize(width: 380, height: 250)
    }
}
