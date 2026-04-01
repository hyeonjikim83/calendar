import XCTest
@testable import CalendarApp

final class CalendarMonthViewModelTests: XCTestCase {
    @MainActor
    func testBeginAndUpdateDragNormalizesReverseRange() async {
        let viewModel = makeViewModel()
        let start = makeDate(year: 2026, month: 4, day: 10)
        let earlier = makeDate(year: 2026, month: 4, day: 7)

        viewModel.beginDrag(at: start)
        viewModel.updateDrag(to: earlier)

        XCTAssertEqual(viewModel.state.dragRange, DateRange(start: earlier, end: start))
        XCTAssertTrue(viewModel.state.isDraggingSelection)
    }

    @MainActor
    func testEndDragPresentsQuickCreateAndStopsDragging() async {
        let viewModel = makeViewModel()
        let start = makeDate(year: 2026, month: 4, day: 10)
        let end = makeDate(year: 2026, month: 4, day: 12)

        viewModel.beginDrag(at: start)
        viewModel.updateDrag(to: end)
        viewModel.endDrag()

        XCTAssertEqual(viewModel.state.dragRange, DateRange(start: start, end: end))
        XCTAssertTrue(viewModel.state.isPresentingQuickCreate)
        XCTAssertFalse(viewModel.state.isDraggingSelection)
    }

    @MainActor
    func testCancelDragClearsTransientSelectionState() async {
        let viewModel = makeViewModel()
        let start = makeDate(year: 2026, month: 4, day: 10)

        viewModel.beginDrag(at: start)
        viewModel.cancelDrag()

        XCTAssertNil(viewModel.state.selectedDate)
        XCTAssertNil(viewModel.state.dragRange)
        XCTAssertFalse(viewModel.state.isDraggingSelection)
    }

    @MainActor
    private func makeViewModel() -> CalendarMonthViewModel {
        let repository = InMemoryEventRepository()
        return CalendarMonthViewModel(
            loadMonthUseCase: LoadMonthUseCase(repository: repository),
            createEventUseCase: CreateEventUseCase(repository: repository),
            updateEventUseCase: UpdateEventUseCase(repository: repository),
            deleteEventUseCase: DeleteEventUseCase(repository: repository),
            calendar: makeCalendar()
        )
    }

    private func makeCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current
        calendar.firstWeekday = 1
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int) -> Date {
        let calendar = makeCalendar()
        let components = DateComponents(timeZone: calendar.timeZone, year: year, month: month, day: day)
        return calendar.date(from: components) ?? Date.distantPast
    }
}

private actor InMemoryEventRepository: EventStoreProtocol {
    private var events: [CalendarEvent] = []

    func loadEvents(in range: DateRange) async throws -> [CalendarEvent] {
        events.filter { event in
            let eventRange = event.normalizedDateRange
            return eventRange.end >= range.start && eventRange.start <= range.end
        }
    }

    func createEvent(_ event: CalendarEvent) async throws -> CalendarEvent {
        events.append(event)
        return event
    }

    func updateEvent(_ event: CalendarEvent) async throws -> CalendarEvent {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else {
            return event
        }

        events[index] = event
        return event
    }

    func deleteEvent(id: UUID) async throws {
        events.removeAll { $0.id == id }
    }

    func loadAllEvents() async throws -> [CalendarEvent] {
        events
    }
}
