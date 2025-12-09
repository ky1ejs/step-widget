import WidgetKit
import SwiftUI

// MARK: - Lock Screen Widget

struct StepCountLockScreenWidget: Widget {
    let kind: String = "StepCountLockScreenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StepProvider()) { entry in
            LockScreenWidgetView(entry: entry)
        }
        .configurationDisplayName("Steps")
        .description("Your step count on the lock screen.")
        .supportedFamilies([.accessoryCircular, .accessoryInline, .accessoryRectangular])
    }
}

struct LockScreenWidgetView: View {
    let entry: StepEntry
    @Environment(\.widgetFamily) var widgetFamily

    var body: some View {
        switch widgetFamily {
        case .accessoryCircular:
            CircularLockScreenView(entry: entry)
        case .accessoryInline:
            InlineLockScreenView(entry: entry)
        case .accessoryRectangular:
            RectangularLockScreenView(entry: entry)
        default:
            CircularLockScreenView(entry: entry)
        }
    }
}

// MARK: - Lock Screen View Variants

struct CircularLockScreenView: View {
    let entry: StepEntry

    private var dailyGoal: Int { 10000 }
    private var progress: Double {
        min(Double(entry.stepCount) / Double(dailyGoal), 1.0)
    }

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()

            VStack(spacing: 2) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 14))
                    .fontWeight(.semibold)

                Text("\(formattedStepCount)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
        }
        .widgetAccentable()
    }

    private var formattedStepCount: String {
        if entry.stepCount >= 1000 {
            let thousands = Double(entry.stepCount) / 1000.0
            return String(format: "%.1fk", thousands)
        }
        return "\(entry.stepCount)"
    }
}

struct InlineLockScreenView: View {
    let entry: StepEntry

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "figure.walk")
            Text("\(entry.stepCount) steps")
        }
    }
}

struct RectangularLockScreenView: View {
    let entry: StepEntry

    private var dailyGoal: Int { 10000 }
    private var progress: Double {
        min(Double(entry.stepCount) / Double(dailyGoal), 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "figure.walk")
                    .font(.headline)
                Text("Steps Today")
                    .font(.headline)
            }

            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("\(entry.stepCount)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                Text("/ \(dailyGoal)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: progress)
                .tint(.accentColor)
        }
        .widgetAccentable()
    }
}

// MARK: - Previews

#Preview(as: .accessoryCircular) {
    StepCountLockScreenWidget()
} timeline: {
    StepEntry(date: .now, stepCount: 5432)
    StepEntry(date: .now, stepCount: 8901)
}

#Preview(as: .accessoryInline) {
    StepCountLockScreenWidget()
} timeline: {
    StepEntry(date: .now, stepCount: 5432)
}

#Preview(as: .accessoryRectangular) {
    StepCountLockScreenWidget()
} timeline: {
    StepEntry(date: .now, stepCount: 7654)
}
