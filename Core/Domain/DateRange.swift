import Foundation

public struct DateRange: Equatable, Codable, Sendable {
    public let start: Date
    public let end: Date

    public init(start: Date, end: Date) {
        if start <= end {
            self.start = start
            self.end = end
        } else {
            self.start = end
            self.end = start
        }
    }

    public func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        let normalizedDate = calendar.startOfDay(for: date)
        let lowerBound = calendar.startOfDay(for: start)
        let upperBound = calendar.startOfDay(for: end)

        return normalizedDate >= lowerBound && normalizedDate <= upperBound
    }

    public func dates(calendar: Calendar = .current) -> [Date] {
        var result: [Date] = []
        var current = calendar.startOfDay(for: start)
        let final = calendar.startOfDay(for: end)

        while current <= final {
            result.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else {
                break
            }
            current = next
        }

        return result
    }

    public var dayCount: Int {
        dates().count
    }
}
