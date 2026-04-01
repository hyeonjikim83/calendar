import Foundation

public struct WidgetDataBridge: Sendable {
    public let loadWidgetDataUseCase: LoadWidgetDataUseCase

    public init(loadWidgetDataUseCase: LoadWidgetDataUseCase) {
        self.loadWidgetDataUseCase = loadWidgetDataUseCase
    }

    public func loadSnapshot() async throws -> WidgetSnapshot {
        try await loadWidgetDataUseCase.execute()
    }
}
