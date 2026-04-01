import Foundation

struct UpdateEventUseCase: Sendable {
    let repository: EventStoreProtocol

    func execute(_ event: CalendarEvent) async throws -> CalendarEvent {
        var updated = event
        updated.updatedAt = Date()
        return try await repository.updateEvent(updated)
    }
}
