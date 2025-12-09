import WidgetKit
import SwiftUI

// MARK: - Timeline Entry

struct StepEntry: TimelineEntry {
    let date: Date
    let stepCount: Int
}

// MARK: - Timeline Provider

struct StepProvider: TimelineProvider {
    func placeholder(in context: Context) -> StepEntry {
        StepEntry(date: Date(), stepCount: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (StepEntry) -> Void) {
        let steps = HealthKitManager.getStepsFromAppGroup()
        let entry = StepEntry(date: Date(), stepCount: steps)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StepEntry>) -> Void) {
        let currentDate = Date()
        let steps = HealthKitManager.getStepsFromAppGroup()

        // Create entries for the next 6 hours, updating every 15 minutes
        var entries: [StepEntry] = []
        for hourOffset in 0..<24 {
            let entryDate = Calendar.current.date(byAdding: .minute, value: hourOffset * 15, to: currentDate)!
            let entry = StepEntry(date: entryDate, stepCount: steps)
            entries.append(entry)
        }

        // Request update at midnight to reset for new day
        let midnight = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: currentDate)!)
        let timeline = Timeline(entries: entries, policy: .after(midnight))
        completion(timeline)
    }
}

// MARK: - Widget Views

struct StepCountWidgetSmallView: View {
    let entry: StepEntry

    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [.blue.opacity(0.8), .purple.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 8) {
                Image(systemName: "figure.walk")
                    .font(.title2)
                    .foregroundStyle(.white)

                Text("\(entry.stepCount)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                Text("steps")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding()
        }
    }
}

struct StepCountWidgetMediumView: View {
    let entry: StepEntry

    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [.blue.opacity(0.8), .purple.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            HStack(spacing: 20) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 50))
                    .foregroundStyle(.white)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Steps")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))

                    Text("\(entry.stepCount)")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("Updated \(entry.date.formatted(date: .omitted, time: .shortened))")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.7))
                }

                Spacer()
            }
            .padding()
        }
    }
}

struct StepCountWidgetLargeView: View {
    let entry: StepEntry

    private var dailyGoal: Int { 10000 }
    private var progress: Double {
        min(Double(entry.stepCount) / Double(dailyGoal), 1.0)
    }

    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [.blue.opacity(0.8), .purple.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 20) {
                HStack {
                    Image(systemName: "figure.walk")
                        .font(.title)
                        .foregroundStyle(.white)

                    Text("Today's Steps")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)

                    Spacer()
                }

                Spacer()

                VStack(spacing: 12) {
                    Text("\(entry.stepCount)")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    ProgressView(value: progress)
                        .tint(.white)
                        .scaleEffect(y: 2)

                    HStack {
                        Text("Goal: \(dailyGoal)")
                        Spacer()
                        Text("\(Int(progress * 100))%")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                }

                Spacer()

                HStack {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text("Updated \(entry.date.formatted(date: .omitted, time: .shortened))")
                        .font(.caption)
                    Spacer()
                }
                .foregroundStyle(.white.opacity(0.7))
            }
            .padding()
        }
    }
}

// MARK: - Widget Configuration

struct StepCountWidget: Widget {
    let kind: String = "StepCountWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StepProvider()) { entry in
            if #available(iOS 17.0, *) {
                WidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                WidgetView(entry: entry)
            }
        }
        .configurationDisplayName("Step Counter")
        .description("Track your daily steps at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct WidgetView: View {
    let entry: StepEntry
    @Environment(\.widgetFamily) var widgetFamily

    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            StepCountWidgetSmallView(entry: entry)
        case .systemMedium:
            StepCountWidgetMediumView(entry: entry)
        case .systemLarge:
            StepCountWidgetLargeView(entry: entry)
        default:
            StepCountWidgetSmallView(entry: entry)
        }
    }
}

// MARK: - Previews

#Preview(as: .systemSmall) {
    StepCountWidget()
} timeline: {
    StepEntry(date: .now, stepCount: 5432)
    StepEntry(date: .now, stepCount: 8901)
}

#Preview(as: .systemMedium) {
    StepCountWidget()
} timeline: {
    StepEntry(date: .now, stepCount: 5432)
}

#Preview(as: .systemLarge) {
    StepCountWidget()
} timeline: {
    StepEntry(date: .now, stepCount: 7654)
}
