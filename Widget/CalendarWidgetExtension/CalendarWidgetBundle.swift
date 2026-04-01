import WidgetKit
import SwiftUI

@available(iOS 17.0, macOS 13.0, *)
#if !SWIFT_PACKAGE
@main
#endif
struct CalendarWidgetBundle: WidgetBundle {
    var body: some Widget {
        CalendarWidget()
    }
}
