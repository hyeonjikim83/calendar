import Foundation

struct DeleteEventUseCase: Sendable {
    let repository: EventStoreProtocol

    func execute(id: UUID) async throws {
        try await repository.deleteEvent(id: id)
    }
}
