import Foundation

struct CalendarMonthEventLayout {
    struct DayPresentation: Equatable {
        let items: [DisplayItem]
        let overflowCount: Int

        static let empty = DayPresentation(items: [], overflowCount: 0)
    }

    struct DisplayItem: Equatable, Identifiable {
        enum Style: Equatable {
            case singleDay
            case multiDay(isSegmentStart: Bool, isSegmentEnd: Bool)
        }

        let id: String
        let eventID: UUID
        let title: String
        let style: Style
        let showsTitle: Bool
    }

    let maxVisibleItemsPerDay: Int

    init(maxVisibleItemsPerDay: Int = 3) {
        self.maxVisibleItemsPerDay = maxVisibleItemsPerDay
    }

    func presentation(for day: MonthModel.DayCell, in month: MonthModel, events: [CalendarEvent], calendar: Calendar) -> DayPresentation {
        let sortedEvents = events
            .filter { $0.occurs(on: day.date, calendar: calendar) }
            .sorted(by: { lhs, rhs in
                let lhsDuration = lhs.normalizedDateRange.dayCount
                let rhsDuration = rhs.normalizedDateRange.dayCount

                if lhs.startDate != rhs.startDate {
                    return lhs.startDate < rhs.startDate
                }

                if lhsDuration != rhsDuration {
                    return lhsDuration > rhsDuration
                }

                return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
            })

        let visible = Array(sortedEvents.prefix(maxVisibleItemsPerDay))
        let overflowCount = max(sortedEvents.count - visible.count, 0)

        let items = visible.map { event in
            displayItem(for: event, on: day, in: month, calendar: calendar)
        }

        return DayPresentation(items: items, overflowCount: overflowCount)
    }

    private func displayItem(for event: CalendarEvent, on day: MonthModel.DayCell, in month: MonthModel, calendar: Calendar) -> DisplayItem {
        let range = event.normalizedDateRange
        let isSingleDay = calendar.isDate(range.start, inSameDayAs: range.end)

        if isSingleDay {
            return DisplayItem(
                id: event.id.uuidString,
                eventID: event.id,
                title: event.title,
                style: .singleDay,
                showsTitle: true
            )
        }

        let isSegmentStart = isSegmentStart(for: event, on: day, in: month, calendar: calendar)
        let isSegmentEnd = isSegmentEnd(for: event, on: day, in: month, calendar: calendar)

        return DisplayItem(
            id: "\(event.id.uuidString)-\(day.id)",
            eventID: event.id,
            title: event.title,
            style: .multiDay(isSegmentStart: isSegmentStart, isSegmentEnd: isSegmentEnd),
            showsTitle: isSegmentStart
        )
    }

    private func isSegmentStart(for event: CalendarEvent, on day: MonthModel.DayCell, in month: MonthModel, calendar: Calendar) -> Bool {
        let start = calendar.startOfDay(for: event.normalizedDateRange.start)

        if calendar.isDate(day.date, inSameDayAs: start) {
            return true
        }

        if day.columnIndex == 0 {
            return true
        }

        if let previous = calendar.date(byAdding: .day, value: -1, to: day.date), month.dayCell(for: previous) == nil {
            return true
        }

        return false
    }

    private func isSegmentEnd(for event: CalendarEvent, on day: MonthModel.DayCell, in month: MonthModel, calendar: Calendar) -> Bool {
        let end = calendar.startOfDay(for: event.normalizedDateRange.end)

        if calendar.isDate(day.date, inSameDayAs: end) {
            return true
        }

        if day.columnIndex == 6 {
            return true
        }

        if let next = calendar.date(byAdding: .day, value: 1, to: day.date), month.dayCell(for: next) == nil {
            return true
        }

        return false
    }
}
