import Foundation

@MainActor
@available(iOS 17.0, macOS 13.0, *)
final class QuickCreateViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var isAllDay: Bool = true
    @Published var notes: String = ""

    let range: DateRange?

    init(range: DateRange?) {
        self.range = range
    }

    var isSaveEnabled: Bool {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
