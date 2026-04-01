import SwiftUI
import WidgetKit
#if SWIFT_PACKAGE
import CalendarAppModule
#endif

@available(iOS 17.0, macOS 13.0, *)
struct CalendarWidgetView: View {
    let entry: CalendarWidgetEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            switch family {
            case .systemMedium:
                mediumWidget
            default:
                smallWidget
            }
        }
        .widgetURL(widgetURL)
    }

    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(entry.snapshot.today, style: .date)
                .font(.system(.headline, design: .rounded))

            Text("Today")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)

            if let first = entry.snapshot.upcomingEvents.first {
                eventRow(first, emphasized: true)
            } else {
                Text("No events")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }

    private var mediumWidget: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.snapshot.today, style: .date)
                    .font(.system(.headline, design: .rounded))

                Text("Upcoming")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)

                Text("\(entry.snapshot.upcomingEvents.count) event\(entry.snapshot.upcomingEvents.count == 1 ? "" : "s")")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 6) {
                if entry.snapshot.upcomingEvents.isEmpty {
                    Text("No upcoming events")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(entry.snapshot.upcomingEvents.prefix(3)) { event in
                        eventRow(event, emphasized: false)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }

    private func eventRow(_ event: CalendarEvent, emphasized: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(event.title)
                .font(.system(emphasized ? .body : .caption, design: .rounded))
                .lineLimit(1)

            Text(eventDateLabel(event))
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.gray.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func eventDateLabel(_ event: CalendarEvent) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateStyle = .short

        if Calendar.current.isDate(event.startDate, inSameDayAs: event.endDate) {
            return formatter.string(from: event.startDate)
        }

        return "\(formatter.string(from: event.startDate)) - \(formatter.string(from: event.endDate))"
    }

    private var widgetURL: URL {
        var components = URLComponents()
        components.scheme = "calendar"
        components.host = "today"
        return components.url ?? URL(string: "calendar://today")!
    }
}

@available(iOS 17.0, macOS 13.0, *)
struct CalendarWidget: Widget {
    let kind: String = "CalendarWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CalendarWidgetTimelineProvider()) { entry in
            CalendarWidgetView(entry: entry)
        }
        .configurationDisplayName("Calendar")
        .description("See today and upcoming events.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
