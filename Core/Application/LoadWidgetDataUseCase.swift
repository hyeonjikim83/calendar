import Foundation

public struct WidgetSnapshot: Equatable, Sendable {
    public let today: Date
    public let upcomingEvents: [CalendarEvent]

    public init(today: Date, upcomingEvents: [CalendarEvent]) {
        self.today = today
        self.upcomingEvents = upcomingEvents
    }
}

public struct LoadWidgetDataUseCase: Sendable {
    public let repository: EventStoreProtocol

    public init(repository: EventStoreProtocol) {
        self.repository = repository
    }

    public func execute(today: Date = Date(), calendar: Calendar = .current) async throws -> WidgetSnapshot {
        let range = DateRange(
            start: calendar.startOfDay(for: today),
            end: calendar.date(byAdding: .day, value: 7, to: today) ?? today
        )

        let events = try await repository.loadEvents(in: range)
        return WidgetSnapshot(today: today, upcomingEvents: events)
    }
}
