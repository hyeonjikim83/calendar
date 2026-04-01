import Foundation

struct AppDependencies {
    let repository: EventStoreProtocol
    let loadMonthUseCase: LoadMonthUseCase
    let createEventUseCase: CreateEventUseCase
    let updateEventUseCase: UpdateEventUseCase
    let deleteEventUseCase: DeleteEventUseCase
    let loadWidgetDataUseCase: LoadWidgetDataUseCase

    static func live() -> AppDependencies {
        let sharedStorage = SharedStorage()
        let repository = LocalEventRepository(sharedStorage: sharedStorage)

        return AppDependencies(
            repository: repository,
            loadMonthUseCase: LoadMonthUseCase(repository: repository),
            createEventUseCase: CreateEventUseCase(repository: repository),
            updateEventUseCase: UpdateEventUseCase(repository: repository),
            deleteEventUseCase: DeleteEventUseCase(repository: repository),
            loadWidgetDataUseCase: LoadWidgetDataUseCase(repository: repository)
        )
    }
}
