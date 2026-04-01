import Foundation

public protocol EventStoreProtocol: Sendable {
    func loadEvents(in range: DateRange) async throws -> [CalendarEvent]
    func createEvent(_ event: CalendarEvent) async throws -> CalendarEvent
    func updateEvent(_ event: CalendarEvent) async throws -> CalendarEvent
    func deleteEvent(id: UUID) async throws
    func loadAllEvents() async throws -> [CalendarEvent]
}
