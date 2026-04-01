import Foundation
import WidgetKit
#if SWIFT_PACKAGE
import CalendarAppModule
#endif

@available(iOS 17.0, macOS 13.0, *)
struct CalendarWidgetTimelineProvider: TimelineProvider {
    typealias Entry = CalendarWidgetEntry

    private let bridge = WidgetDataBridge(
        loadWidgetDataUseCase: LoadWidgetDataUseCase(
            repository: LocalEventRepository(sharedStorage: SharedStorage())
        )
    )

    func placeholder(in context: Context) -> CalendarWidgetEntry {
        CalendarWidgetEntry(date: Date(), snapshot: WidgetSnapshot(today: Date(), upcomingEvents: []))
    }

    func getSnapshot(in context: Context, completion: @escaping (CalendarWidgetEntry) -> Void) {
        Task {
            completion(await loadEntry())
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CalendarWidgetEntry>) -> Void) {
        Task {
            let entry = await loadEntry()
            let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
            completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
        }
    }

    private func loadEntry() async -> CalendarWidgetEntry {
        do {
            let snapshot = try await bridge.loadSnapshot()
            return CalendarWidgetEntry(date: Date(), snapshot: snapshot)
        } catch {
            return CalendarWidgetEntry(date: Date(), snapshot: WidgetSnapshot(today: Date(), upcomingEvents: []))
        }
    }
}
