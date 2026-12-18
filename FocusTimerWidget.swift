import WidgetKit
import SwiftUI

struct FocusTimerTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> FocusTimerWidgetEntry {
        FocusTimerWidgetEntry(date: .now, value: FocusTimerStore.load())
    }

    func getSnapshot(in context: Context, completion: @escaping (FocusTimerWidgetEntry) -> Void) {
        completion(FocusTimerWidgetEntry(date: .now, value: FocusTimerStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FocusTimerWidgetEntry>) -> Void) {
        let value = FocusTimerStore.load()
        let entry = FocusTimerWidgetEntry(date: .now, value: value)
        let refreshDate = value.isRunning
            ? Date().addingTimeInterval(max(1, value.remaining))
            : Date().addingTimeInterval(60 * 30)
        completion(Timeline(entries: [entry], policy: .after(refreshDate)))
    }
}

struct FocusTimerWidgetEntry: TimelineEntry {
    let date: Date
    let value: FocusTimerEntry
}

struct FocusTimerWidgetView: View {
    var entry: FocusTimerWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.value.phase.title)
                .font(.headline)
                .foregroundStyle(.secondary)

            if entry.value.isRunning, let endDate = entry.value.endDate {
                Text(timerInterval: .now...endDate, countsDown: true)
                    .font(.system(size: 34, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.7)
                ProgressView(timerInterval: .now...endDate, countsDown: false)
                    .tint(.accentColor)
            } else {
                HStack(alignment: .bottom) {
                    Text(entry.value.formattedRemaining)
                        .font(.system(size: 34, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .minimumScaleFactor(0.7)

                    Spacer()

                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                }
                ProgressView(value: entry.value.progress)
                    .tint(.accentColor)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
        .padding()
    }
}

struct FocusTimerWidget: Widget {
    let kind = "FocusTimerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FocusTimerTimelineProvider()) { entry in
            FocusTimerWidgetView(entry: entry)
        }
        .configurationDisplayName("Mac n' Focus")
        .description("Keep your focus visible on the macOS desktop.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
