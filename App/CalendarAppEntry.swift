import SwiftUI

@available(iOS 17.0, macOS 13.0, *)
struct CalendarAppEntry: View {
    @StateObject private var viewModel: CalendarMonthViewModel

    init(dependencies: AppDependencies) {
        _viewModel = StateObject(
            wrappedValue: CalendarMonthViewModel(
                loadMonthUseCase: dependencies.loadMonthUseCase,
                createEventUseCase: dependencies.createEventUseCase,
                updateEventUseCase: dependencies.updateEventUseCase,
                deleteEventUseCase: dependencies.deleteEventUseCase
            )
        )
    }

    var body: some View {
        NavigationStack {
            CalendarMonthView(viewModel: viewModel)
        }
    }
}
