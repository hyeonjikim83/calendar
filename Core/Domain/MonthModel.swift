import Foundation

struct MonthModel: Equatable, Sendable {
    enum MonthRelation: String, Equatable, Sendable {
        case previous
        case current
        case next
    }

    struct DayCell: Identifiable, Equatable, Sendable {
        let id: String
        let date: Date
        let dayNumberText: String
        let weekIndex: Int
        let columnIndex: Int
        let monthRelation: MonthRelation
        let isToday: Bool
        let isWeekend: Bool
        let isFirstDayOfMonth: Bool
        let isLastDayOfMonth: Bool

        var isInDisplayedMonth: Bool {
            monthRelation == .current
        }
    }

    let monthStart: Date
    let visibleDays: [DayCell]
    let calendar: Calendar

    init(monthStart: Date, calendar: Calendar = .current, today: Date = Date()) {
        self.calendar = calendar
        self.monthStart = calendar.startOfMonth(for: monthStart)
        self.visibleDays = MonthModel.makeVisibleDays(monthStart: self.monthStart, calendar: calendar, today: today)
    }

    var title: String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월"
        return formatter.string(from: monthStart)
    }

    var weeks: [[DayCell]] {
        stride(from: 0, to: visibleDays.count, by: 7).map { start in
            Array(visibleDays[start..<min(start + 7, visibleDays.count)])
        }
    }

    var firstVisibleDate: Date? {
        visibleDays.first?.date
    }

    var lastVisibleDate: Date? {
        visibleDays.last?.date
    }

    func indexOfDay(containing date: Date) -> Int? {
        visibleDays.firstIndex { calendar.isDate($0.date, inSameDayAs: date) }
    }

    func dayCell(for date: Date) -> DayCell? {
        guard let index = indexOfDay(containing: date) else {
            return nil
        }

        return visibleDays[index]
    }

    private static func makeVisibleDays(monthStart: Date, calendar: Calendar, today: Date) -> [DayCell] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: monthStart),
              let monthEnd = calendar.date(byAdding: .day, value: -1, to: monthInterval.end),
              let firstVisibleDate = calendar.date(byAdding: .day, value: -leadingOffset(for: monthStart, calendar: calendar), to: monthInterval.start)
        else {
            return []
        }

        return (0..<42).compactMap { index in
            guard let date = calendar.date(byAdding: .day, value: index, to: firstVisibleDate) else {
                return nil
            }

            let normalizedDate = calendar.startOfDay(for: date)
            let relation = monthRelation(for: normalizedDate, monthStart: monthStart, monthEnd: monthEnd, calendar: calendar)
            let dayNumber = calendar.component(.day, from: normalizedDate)
            let weekIndex = index / 7
            let columnIndex = index % 7

            return DayCell(
                id: dayIdentifier(for: normalizedDate),
                date: normalizedDate,
                dayNumberText: String(dayNumber),
                weekIndex: weekIndex,
                columnIndex: columnIndex,
                monthRelation: relation,
                isToday: calendar.isDate(normalizedDate, inSameDayAs: today),
                isWeekend: calendar.isDateInWeekend(normalizedDate),
                isFirstDayOfMonth: calendar.isDate(normalizedDate, inSameDayAs: monthInterval.start),
                isLastDayOfMonth: calendar.isDate(normalizedDate, inSameDayAs: monthEnd)
            )
        }
    }

    private static func leadingOffset(for monthStart: Date, calendar: Calendar) -> Int {
        let weekday = calendar.component(.weekday, from: monthStart)
        return (weekday - calendar.firstWeekday + 7) % 7
    }

    private static func monthRelation(for date: Date, monthStart: Date, monthEnd: Date, calendar: Calendar) -> MonthRelation {
        if date < calendar.startOfDay(for: monthStart) {
            return .previous
        }

        if date > calendar.startOfDay(for: monthEnd) {
            return .next
        }

        return .current
    }

    private static func dayIdentifier(for date: Date) -> String {
        let components = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        return String(format: "%04d-%02d-%02d", year, month, day)
    }
}

private extension Calendar {
    func startOfMonth(for inputDate: Date) -> Date {
        self.date(from: self.dateComponents([.year, .month], from: inputDate)) ?? startOfDay(for: inputDate)
    }
}
