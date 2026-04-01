import Foundation

@MainActor
@available(iOS 17.0, macOS 13.0, *)
final class CalendarMonthViewModel: ObservableObject {
    @Published private(set) var state: CalendarMonthState

    private let eventLayout = CalendarMonthEventLayout()
    private let loadMonthUseCase: LoadMonthUseCase
    private let createEventUseCase: CreateEventUseCase
    private let updateEventUseCase: UpdateEventUseCase
    private let deleteEventUseCase: DeleteEventUseCase
    private let calendar: Calendar

    init(
        loadMonthUseCase: LoadMonthUseCase,
        createEventUseCase: CreateEventUseCase,
        updateEventUseCase: UpdateEventUseCase,
        deleteEventUseCase: DeleteEventUseCase,
        calendar: Calendar = .current
    ) {
        self.loadMonthUseCase = loadMonthUseCase
        self.createEventUseCase = createEventUseCase
        self.updateEventUseCase = updateEventUseCase
        self.deleteEventUseCase = deleteEventUseCase
        self.calendar = calendar
        self.state = CalendarMonthState(calendar: calendar)

        Task {
            await loadMonth()
        }
    }

    func loadMonth() async {
        state.month = MonthModel(monthStart: state.visibleMonthStart, calendar: calendar)

        do {
            state.events = try await loadMonthUseCase.execute(monthStart: state.visibleMonthStart, calendar: calendar)
        } catch {
            state.events = []
        }
    }

    func showPreviousMonth() {
        guard let month = calendar.date(byAdding: .month, value: -1, to: state.visibleMonthStart) else {
            return
        }
        state.visibleMonthStart = month
        Task { await loadMonth() }
    }

    func showNextMonth() {
        guard let month = calendar.date(byAdding: .month, value: 1, to: state.visibleMonthStart) else {
            return
        }
        state.visibleMonthStart = month
        Task { await loadMonth() }
    }

    func goToToday() {
        state = CalendarMonthState(today: Date(), calendar: calendar)
        Task { await loadMonth() }
    }

    func handleDateTap(_ date: Date) {
        guard state.isDraggingSelection == false else {
            return
        }

        state.selectedDate = date
        state.dragRange = DateRange(start: date, end: date)
        state.isPresentingQuickCreate = true
    }

    func beginDrag(at date: Date) {
        state.selectedDate = date
        state.dragRange = DateRange(start: date, end: date)
        state.isDraggingSelection = true
    }

    func updateDrag(to date: Date) {
        guard let start = state.selectedDate else { return }
        state.dragRange = DateRange(start: start, end: date)
        state.isDraggingSelection = true
    }

    func endDrag() {
        guard state.dragRange != nil else { return }
        state.isDraggingSelection = false
        state.isPresentingQuickCreate = true
    }

    func cancelDrag() {
        state.isDraggingSelection = false
        state.selectedDate = nil
        state.dragRange = nil
    }

    func selectEvent(_ event: CalendarEvent) {
        state.selectedEvent = event
        state.isPresentingEventDetail = true
    }

    func createEvent(title: String, isAllDay: Bool = true, notes: String? = nil) async {
        guard let range = state.dragRange, title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            return
        }

        do {
            _ = try await createEventUseCase.execute(title: title, range: range, isAllDay: isAllDay, notes: notes)
            state.isPresentingQuickCreate = false
            state.dragRange = nil
            state.selectedDate = nil
            state.isDraggingSelection = false
            await loadMonth()
        } catch {
        }
    }

    func updateEvent(_ event: CalendarEvent) async {
        do {
            _ = try await updateEventUseCase.execute(event)
            state.isPresentingEventDetail = false
            state.selectedEvent = nil
            await loadMonth()
        } catch {
        }
    }

    func deleteSelectedEvent() async {
        guard let event = state.selectedEvent else { return }

        do {
            try await deleteEventUseCase.execute(id: event.id)
            state.isPresentingEventDetail = false
            state.selectedEvent = nil
            await loadMonth()
        } catch {
        }
    }

    func dismissQuickCreate() {
        state.isPresentingQuickCreate = false
        state.isDraggingSelection = false
        state.selectedDate = nil
        state.dragRange = nil
    }

    func dayPresentation(for day: MonthModel.DayCell) -> CalendarMonthEventLayout.DayPresentation {
        eventLayout.presentation(for: day, in: state.month, events: state.events, calendar: calendar)
    }
}
