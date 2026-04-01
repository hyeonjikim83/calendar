import Foundation

public actor LocalEventRepository: EventStoreProtocol {
    private let sharedStorage: SharedStorage
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(sharedStorage: SharedStorage) {
        self.sharedStorage = sharedStorage
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    public func loadEvents(in range: DateRange) async throws -> [CalendarEvent] {
        try await loadAllEvents().filter { event in
            let eventRange = event.normalizedDateRange
            return eventRange.end >= range.start && eventRange.start <= range.end
        }
    }

    public func createEvent(_ event: CalendarEvent) async throws -> CalendarEvent {
        var events = try readEvents()
        events.append(event)
        try writeEvents(events)
        return event
    }

    public func updateEvent(_ event: CalendarEvent) async throws -> CalendarEvent {
        var events = try readEvents()
        guard let index = events.firstIndex(where: { $0.id == event.id }) else {
            throw RepositoryError.eventNotFound
        }

        events[index] = event
        try writeEvents(events)
        return event
    }

    public func deleteEvent(id: UUID) async throws {
        let original = try readEvents()
        let filtered = original.filter { $0.id != id }

        guard filtered.count != original.count else {
            throw RepositoryError.eventNotFound
        }

        try writeEvents(filtered)
    }

    public func loadAllEvents() async throws -> [CalendarEvent] {
        try readEvents().sorted { lhs, rhs in
            lhs.startDate < rhs.startDate
        }
    }

    private func readEvents() throws -> [CalendarEvent] {
        let url = sharedStorage.fileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            return []
        }

        let data = try Data(contentsOf: url)
        if data.isEmpty {
            return []
        }

        return try decoder.decode([CalendarEvent].self, from: data)
    }

    private func writeEvents(_ events: [CalendarEvent]) throws {
        let url = sharedStorage.fileURL
        let directory = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try encoder.encode(events)
        try data.write(to: url, options: .atomic)
    }
}

extension LocalEventRepository {
    public enum RepositoryError: Error {
        case eventNotFound
    }
}
