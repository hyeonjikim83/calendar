import Foundation

public struct CalendarEvent: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var startDate: Date
    public var endDate: Date
    public var isAllDay: Bool
    public var notes: String?
    public let createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool = true,
        notes: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public var normalizedDateRange: DateRange {
        DateRange(start: min(startDate, endDate), end: max(startDate, endDate))
    }

    public func occurs(on date: Date, calendar: Calendar = .current) -> Bool {
        normalizedDateRange.contains(date, calendar: calendar)
    }
}
