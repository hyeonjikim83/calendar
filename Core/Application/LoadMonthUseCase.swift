import Foundation

struct LoadMonthUseCase: Sendable {
    let repository: EventStoreProtocol

    func execute(monthStart: Date, calendar: Calendar = .current) async throws -> [CalendarEvent] {
        let month = MonthModel(monthStart: monthStart, calendar: calendar)
        guard let first = month.visibleDays.first?.date,
              let last = month.visibleDays.last?.date else {
            return []
        }

        return try await repository.loadEvents(in: DateRange(start: first, end: last))
    }
}
