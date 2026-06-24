import WidgetKit
import SwiftUI

struct WorthItEntry: TimelineEntry {
    let date: Date
}

struct WorthItProvider: TimelineProvider {
    func placeholder(in context: Context) -> WorthItEntry {
        WorthItEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (WorthItEntry) -> Void) {
        completion(WorthItEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WorthItEntry>) -> Void) {
        let entry = WorthItEntry(date: .now)
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

struct WorthItWidgetEntryView: View {
    var entry: WorthItProvider.Entry

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "scalemass")
                .font(.title)
                .foregroundStyle(.tint)

            Text("算一算")
                .font(.caption)
                .fontWeight(.medium)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct WorthItWidget: Widget {
    let kind: String = "WorthItWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WorthItProvider()) { entry in
            WorthItWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("贵不贵")
        .description("快速打开计算器")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    WorthItWidget()
} timeline: {
    WorthItEntry(date: .now)
}
