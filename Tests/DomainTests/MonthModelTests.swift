import XCTest
@testable import CalendarApp

final class MonthModelTests: XCTestCase {
    func testMonthModelAlwaysProducesSixWeeks() {
        let calendar = makeCalendar(timeZoneIdentifier: "Asia/Seoul", firstWeekday: 1)
        let month = MonthModel(monthStart: makeDate(year: 2026, month: 4, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2026, month: 4, day: 1, calendar: calendar))

        XCTAssertEqual(month.visibleDays.count, 42)
        XCTAssertEqual(month.weeks.count, 6)
        XCTAssertTrue(month.weeks.allSatisfy { $0.count == 7 })
    }

    func testMonthModelUsesLeadingDaysFromPreviousMonth() {
        let calendar = makeCalendar(timeZoneIdentifier: "Asia/Seoul", firstWeekday: 1)
        let month = MonthModel(monthStart: makeDate(year: 2026, month: 4, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2026, month: 4, day: 1, calendar: calendar))

        XCTAssertEqual(month.visibleDays.first?.id, "2026-03-29")
        XCTAssertEqual(month.visibleDays.first?.monthRelation, .previous)
        XCTAssertEqual(month.visibleDays[3].id, "2026-04-01")
        XCTAssertEqual(month.visibleDays[3].monthRelation, .current)
    }

    func testMonthModelRespectsFirstWeekdayVariation() {
        let mondayFirstCalendar = makeCalendar(timeZoneIdentifier: "Asia/Seoul", firstWeekday: 2)
        let month = MonthModel(monthStart: makeDate(year: 2026, month: 4, day: 1, calendar: mondayFirstCalendar), calendar: mondayFirstCalendar, today: makeDate(year: 2026, month: 4, day: 1, calendar: mondayFirstCalendar))

        XCTAssertEqual(month.visibleDays.first?.id, "2026-03-30")
        XCTAssertEqual(month.visibleDays[2].id, "2026-04-01")
        XCTAssertEqual(month.visibleDays[2].columnIndex, 2)
    }

    func testMonthModelHandlesLeapYearFebruary() {
        let calendar = makeCalendar(timeZoneIdentifier: "Asia/Seoul", firstWeekday: 1)
        let month = MonthModel(monthStart: makeDate(year: 2024, month: 2, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2024, month: 2, day: 10, calendar: calendar))

        XCTAssertTrue(month.visibleDays.contains(where: { $0.id == "2024-02-29" && $0.monthRelation == .current }))
        XCTAssertEqual(month.visibleDays.filter(\.isLastDayOfMonth).map(\.id), ["2024-02-29"])
    }

    func testMonthModelProvidesStableIdentityAcrossDSTBoundary() {
        let calendar = makeCalendar(timeZoneIdentifier: "America/Los_Angeles", firstWeekday: 1)
        let month = MonthModel(monthStart: makeDate(year: 2025, month: 3, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2025, month: 9, day: 1, calendar: calendar))

        XCTAssertNotNil(month.dayCell(for: makeDate(year: 2025, month: 3, day: 9, calendar: calendar)))
        XCTAssertEqual(month.dayCell(for: makeDate(year: 2025, month: 3, day: 9, calendar: calendar))?.id, "2025-03-09")
        XCTAssertEqual(month.dayCell(for: makeDate(year: 2025, month: 3, day: 9, calendar: calendar))?.weekIndex, 2)
    }

    func testMonthModelMarksFirstAndLastDayOfMonth() {
        let calendar = makeCalendar(timeZoneIdentifier: "Asia/Seoul", firstWeekday: 1)
        let month = MonthModel(monthStart: makeDate(year: 2026, month: 5, day: 1, calendar: calendar), calendar: calendar, today: makeDate(year: 2026, month: 5, day: 15, calendar: calendar))

        XCTAssertEqual(month.visibleDays.filter(\.isFirstDayOfMonth).map(\.id), ["2026-05-01"])
        XCTAssertEqual(month.visibleDays.filter(\.isLastDayOfMonth).map(\.id), ["2026-05-31"])
    }

    private func makeCalendar(timeZoneIdentifier: String, firstWeekday: Int) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(identifier: timeZoneIdentifier) ?? TimeZone(secondsFromGMT: 0) ?? .current
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int, calendar: Calendar) -> Date {
        let components = DateComponents(timeZone: calendar.timeZone, year: year, month: month, day: day)
        return calendar.date(from: components) ?? Date.distantPast
    }
}
