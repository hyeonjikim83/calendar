import XCTest
@testable import CalendarApp

final class CalendarMonthEventLayoutTests: XCTestCase {
    func testSingleDayAndOverflowPresentation() {
        let calendar = makeCalendar()
        let month = MonthModel(monthStart: makeDate(year: 2026, month: 4, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2026, month: 4, day: 1, calendar: calendar))
        let day = month.dayCell(for: makeDate(year: 2026, month: 4, day: 10, calendar: calendar))!
        let layout = CalendarMonthEventLayout(maxVisibleItemsPerDay: 3)

        let events = [
            makeEvent(title: "A", startDay: 10, endDay: 10, calendar: calendar),
            makeEvent(title: "B", startDay: 10, endDay: 10, calendar: calendar),
            makeEvent(title: "C", startDay: 10, endDay: 10, calendar: calendar),
            makeEvent(title: "D", startDay: 10, endDay: 10, calendar: calendar)
        ]

        let presentation = layout.presentation(for: day, in: month, events: events, calendar: calendar)

        XCTAssertEqual(presentation.items.count, 3)
        XCTAssertEqual(presentation.overflowCount, 1)
        XCTAssertTrue(presentation.items.allSatisfy { $0.style == .singleDay })
    }

    func testMultiDayEventShowsTitleOnlyAtSegmentStart() {
        let calendar = makeCalendar()
        let month = MonthModel(monthStart: makeDate(year: 2026, month: 4, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2026, month: 4, day: 1, calendar: calendar))
        let layout = CalendarMonthEventLayout(maxVisibleItemsPerDay: 3)
        let event = makeEvent(title: "Trip", startDay: 8, endDay: 10, calendar: calendar)

        let startDay = month.dayCell(for: makeDate(year: 2026, month: 4, day: 8, calendar: calendar))!
        let middleDay = month.dayCell(for: makeDate(year: 2026, month: 4, day: 9, calendar: calendar))!

        let startPresentation = layout.presentation(for: startDay, in: month, events: [event], calendar: calendar)
        let middlePresentation = layout.presentation(for: middleDay, in: month, events: [event], calendar: calendar)

        XCTAssertEqual(startPresentation.items.first?.showsTitle, true)
        XCTAssertEqual(middlePresentation.items.first?.showsTitle, false)
    }

    func testWeekBoundaryCreatesNewSegmentStart() {
        let calendar = makeCalendar()
        let month = MonthModel(monthStart: makeDate(year: 2026, month: 4, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2026, month: 4, day: 1, calendar: calendar))
        let layout = CalendarMonthEventLayout(maxVisibleItemsPerDay: 3)
        let event = makeEvent(title: "Festival", startDay: 10, endDay: 14, calendar: calendar)
        let mondayLikeNextRow = month.dayCell(for: makeDate(year: 2026, month: 4, day: 12, calendar: calendar))!

        let presentation = layout.presentation(for: mondayLikeNextRow, in: month, events: [event], calendar: calendar)

        XCTAssertEqual(presentation.items.first?.showsTitle, true)
        if case let .multiDay(isSegmentStart, isSegmentEnd)? = presentation.items.first?.style {
            XCTAssertTrue(isSegmentStart)
            XCTAssertFalse(isSegmentEnd)
        } else {
            XCTFail("Expected multi-day item")
        }
    }

    private func makeCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current
        calendar.firstWeekday = 1
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int, calendar: Calendar) -> Date {
        let components = DateComponents(timeZone: calendar.timeZone, year: year, month: month, day: day)
        return calendar.date(from: components) ?? Date.distantPast
    }

    private func makeEvent(title: String, startDay: Int, endDay: Int, calendar: Calendar) -> CalendarEvent {
        CalendarEvent(
            title: title,
            startDate: makeDate(year: 2026, month: 4, day: startDay, calendar: calendar),
            endDate: makeDate(year: 2026, month: 4, day: endDay, calendar: calendar),
            isAllDay: true
        )
    }
}
