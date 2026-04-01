import Foundation

struct CalendarMonthState: Equatable {
    var visibleMonthStart: Date
    var month: MonthModel
    var events: [CalendarEvent]
    var selectedDate: Date?
    var dragRange: DateRange?
    var isDraggingSelection: Bool
    var isPresentingQuickCreate: Bool
    var isPresentingEventDetail: Bool
    var selectedEvent: CalendarEvent?

    init(today: Date = Date(), calendar: Calendar = .current) {
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: today)) ?? today
        visibleMonthStart = start
        month = MonthModel(monthStart: start, calendar: calendar, today: today)
        events = []
        selectedDate = nil
        dragRange = nil
        isDraggingSelection = false
        isPresentingQuickCreate = false
        isPresentingEventDetail = false
        selectedEvent = nil
    }
}
