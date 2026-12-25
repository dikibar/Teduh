import SwiftUI
import WidgetKit

@main
struct TeduhWidgetBundle: WidgetBundle {
    var body: some Widget {
        PintasanWidget()
    }
}

/// Pintasan statis: mengetuknya membuka menu Teduh. Tidak menampilkan data apa pun.
struct PintasanWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Pintasan", provider: PintasanProvider()) { _ in
            PintasanView()
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Buka Teduh")
        .description("Buka pilihan jeda langsung dari muka jam.")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular])
    }
}

struct PintasanEntry: TimelineEntry {
    let date: Date
}

struct PintasanProvider: TimelineProvider {
    func placeholder(in context: Context) -> PintasanEntry {
        PintasanEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (PintasanEntry) -> Void) {
        completion(PintasanEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PintasanEntry>) -> Void) {
        completion(Timeline(entries: [PintasanEntry(date: .now)], policy: .never))
    }
}

struct PintasanView: View {
    @Environment(\.widgetFamily) private var ukuran

    var body: some View {
        switch ukuran {
        case .accessoryRectangular:
            Label("Buka Teduh", systemImage: "leaf.fill")
                .font(.headline)
        default:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "leaf.fill")
                    .font(.title2)
                    .widgetAccentable()
            }
            .accessibilityElement()
            .accessibilityLabel("Buka Teduh")
        }
    }
}

#Preview("Bulat", as: .accessoryCircular) {
    PintasanWidget()
} timeline: {
    PintasanEntry(date: .now)
}

#Preview("Persegi", as: .accessoryRectangular) {
    PintasanWidget()
} timeline: {
    PintasanEntry(date: .now)
}
