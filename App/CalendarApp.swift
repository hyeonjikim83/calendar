import SwiftUI

@available(iOS 17.0, macOS 13.0, *)
#if !SWIFT_PACKAGE
@main
#endif
struct CalendarApp: App {
    private let dependencies = AppDependencies.live()

    var body: some Scene {
        WindowGroup {
            CalendarAppEntry(dependencies: dependencies)
        }
    }
}
