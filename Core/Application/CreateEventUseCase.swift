import Foundation

struct CreateEventUseCase: Sendable {
    let repository: EventStoreProtocol

    func execute(title: String, range: DateRange, isAllDay: Bool = true, notes: String? = nil) async throws -> CalendarEvent {
        let event = CalendarEvent(
            title: title,
            startDate: range.start,
            endDate: range.end,
            isAllDay: isAllDay,
            notes: notes
        )

        return try await repository.createEvent(event)
    }
}
