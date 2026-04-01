import SwiftUI

@available(iOS 17.0, macOS 13.0, *)
struct CalendarMonthView: View {
    @ObservedObject var viewModel: CalendarMonthViewModel
    @State private var dayFrames: [String: CGRect] = [:]
    @State private var activeDragDayID: String?
    @State private var didExceedDragThreshold = false

    private let dragThreshold: CGFloat = 8

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)
    }

    private var quickCreateBinding: Binding<Bool> {
        Binding(
            get: { viewModel.state.isPresentingQuickCreate },
            set: { isPresented in
                if isPresented == false {
                    viewModel.dismissQuickCreate()
                }
            }
        )
    }

    private var eventDetailBinding: Binding<Bool> {
        Binding(get: { viewModel.state.isPresentingEventDetail }, set: { _ in })
    }

    var body: some View {
        VStack(spacing: CalendarDesignTokens.Spacing.large) {
            header
            dayGrid
        }
        .navigationTitle(viewModel.state.month.title)
        .sheet(isPresented: quickCreateBinding) {
            QuickCreateSheet(viewModel: QuickCreateViewModel(range: viewModel.state.dragRange)) { draft in
                Task {
                    await viewModel.createEvent(
                        title: draft.title,
                        isAllDay: draft.isAllDay,
                        notes: draft.notes
                    )
                }
            }
        }
        .sheet(isPresented: eventDetailBinding) {
            if let selectedEvent = viewModel.state.selectedEvent {
                EventDetailSheet(event: selectedEvent) { updated in
                    Task { await viewModel.updateEvent(updated) }
                } onDelete: {
                    Task { await viewModel.deleteSelectedEvent() }
                }
            }
        }
    }

    private var dayGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(viewModel.state.month.visibleDays) { day in
                    dayCell(for: day)
                }
            }
            .padding(.horizontal, CalendarDesignTokens.Spacing.medium)
            .coordinateSpace(name: "calendar-grid")
            .onPreferenceChange(DayCellFramePreferenceKey.self) { dayFrames = $0 }
            .contentShape(Rectangle())
            .gesture(dayGridDragGesture)
        }
    }

    private func dayCell(for day: MonthModel.DayCell) -> some View {
        let presentation = viewModel.dayPresentation(for: day)
        let isSelected = viewModel.state.dragRange?.contains(day.date, calendar: viewModel.state.month.calendar) ?? false
        let isRangeStart = matches(day.date, viewModel.state.dragRange?.start)
        let isRangeEnd = matches(day.date, viewModel.state.dragRange?.end)

        return VStack(alignment: .leading, spacing: 6) {
            Text(day.dayNumberText)
                .font(.system(size: 16, weight: day.isToday ? .bold : .regular, design: .rounded))
                .foregroundStyle(day.isInDisplayedMonth ? Color.primary : Color.secondary)

            if presentation.items.isEmpty {
                Spacer(minLength: 22)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(presentation.items) { item in
                        eventItemView(item)
                    }

                    if presentation.overflowCount > 0 {
                        Text("+\(presentation.overflowCount)")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .topLeading)
        .padding(6)
        .background(cellBackground(for: day, isSelected: isSelected, isRangeStart: isRangeStart, isRangeEnd: isRangeEnd))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .contentShape(RoundedRectangle(cornerRadius: 10))
        .background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: DayCellFramePreferenceKey.self,
                    value: [day.id: proxy.frame(in: .named("calendar-grid"))]
                )
            }
        )
        .onTapGesture {
            viewModel.handleDateTap(day.date)
        }
    }

    @ViewBuilder
    private func eventItemView(_ item: CalendarMonthEventLayout.DisplayItem) -> some View {
        switch item.style {
        case .singleDay:
            Text(item.title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .lineLimit(1)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 4))

        case let .multiDay(isSegmentStart, isSegmentEnd):
            Text(item.showsTitle ? item.title : "")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemMint).opacity(0.22))
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: isSegmentStart ? 8 : 2,
                        bottomLeadingRadius: isSegmentStart ? 8 : 2,
                        bottomTrailingRadius: isSegmentEnd ? 8 : 2,
                        topTrailingRadius: isSegmentEnd ? 8 : 2
                    )
                )
        }
    }

    private var dayGridDragGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("calendar-grid"))
            .onChanged { value in
                guard let hoveredDay = hoveredDay(for: value.location) else {
                    return
                }

                let distance = hypot(value.translation.width, value.translation.height)

                if activeDragDayID == nil {
                    activeDragDayID = hoveredDay.id
                    viewModel.beginDrag(at: hoveredDay.date)
                }

                if distance >= dragThreshold {
                    didExceedDragThreshold = true
                }

                if didExceedDragThreshold, activeDragDayID != hoveredDay.id {
                    activeDragDayID = hoveredDay.id
                    viewModel.updateDrag(to: hoveredDay.date)
                }
            }
            .onEnded { value in
                defer {
                    activeDragDayID = nil
                    didExceedDragThreshold = false
                }

                guard let hoveredDay = hoveredDay(for: value.location) ?? hoveredDay(for: value.startLocation) else {
                    viewModel.cancelDrag()
                    return
                }

                if didExceedDragThreshold {
                    viewModel.updateDrag(to: hoveredDay.date)
                    viewModel.endDrag()
                } else {
                    viewModel.cancelDrag()
                    viewModel.handleDateTap(hoveredDay.date)
                }
            }
    }

    @ViewBuilder
    private func cellBackground(for day: MonthModel.DayCell, isSelected: Bool, isRangeStart: Bool, isRangeEnd: Bool) -> some View {
        let baseColor = day.isToday ? Color(.systemMint).opacity(0.15) : Color.clear

        if isSelected {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(baseColor)

                RoundedRectangle(cornerRadius: selectionCornerRadius(isRangeStart: isRangeStart, isRangeEnd: isRangeEnd))
                    .fill(Color(.systemMint).opacity(day.isInDisplayedMonth ? 0.24 : 0.12))
                    .overlay {
                        if isRangeStart || isRangeEnd {
                            RoundedRectangle(cornerRadius: selectionCornerRadius(isRangeStart: isRangeStart, isRangeEnd: isRangeEnd))
                                .stroke(Color(.systemMint).opacity(0.45), lineWidth: 1)
                        }
                    }
            }
        } else {
            RoundedRectangle(cornerRadius: 10)
                .fill(baseColor)
        }
    }

    private func selectionCornerRadius(isRangeStart: Bool, isRangeEnd: Bool) -> CGFloat {
        (isRangeStart || isRangeEnd) ? 10 : 6
    }

    private func hoveredDay(for location: CGPoint) -> MonthModel.DayCell? {
        guard let match = dayFrames.first(where: { $0.value.contains(location) }) else {
            return nil
        }

        return viewModel.state.month.visibleDays.first(where: { $0.id == match.key })
    }

    private func matches(_ lhs: Date, _ rhs: Date?) -> Bool {
        guard let rhs else { return false }
        return viewModel.state.month.calendar.isDate(lhs, inSameDayAs: rhs)
    }

    private var header: some View {
        HStack {
            Button(action: viewModel.showPreviousMonth) {
                Image(systemName: "chevron.left")
            }

            Spacer()

            Button("Today", action: viewModel.goToToday)

            Spacer()

            Button(action: viewModel.showNextMonth) {
                Image(systemName: "chevron.right")
            }
        }
        .padding(.horizontal, CalendarDesignTokens.Spacing.medium)
    }
}

private struct DayCellFramePreferenceKey: PreferenceKey {
    static var defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}
