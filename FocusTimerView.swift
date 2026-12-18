import SwiftUI
import WidgetKit

struct FocusTimerView: View {
    @ObservedObject var timer: FocusTimer

    var body: some View {
        VStack(spacing: 18) {
            Text(timer.phase.title)
                .font(.headline)
                .foregroundStyle(.secondary)

            ZStack {
                Circle()
                    .stroke(.quaternary, lineWidth: 10)
                Circle()
                    .trim(from: 0, to: timer.progress)
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                Text(timer.formattedRemaining)
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
                    .monospacedDigit()
            }
            .frame(width: 150, height: 150)

            HStack {
                Button(timer.isRunning ? "Pause" : "Start") {
                    timer.isRunning ? timer.pause() : timer.start()
                }
                .buttonStyle(.borderedProminent)

                Button("Reset", action: timer.reset)
                Button("Switch", action: timer.switchPhase)
            }
        }
        .padding(24)
        .onChange(of: timer.remaining) { _, _ in persist(reloadWidget: !timer.isRunning) }
        .onChange(of: timer.isRunning) { _, _ in persist(reloadWidget: true) }
        .onChange(of: timer.phase) { _, _ in persist(reloadWidget: true) }
    }

    private func persist(reloadWidget: Bool) {
        FocusTimerStore.save(
            phase: timer.phase,
            remaining: timer.remaining,
            endDate: timer.endDate,
            isRunning: timer.isRunning
        )
        if reloadWidget {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
