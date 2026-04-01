import Foundation
import WidgetKit
#if SWIFT_PACKAGE
import CalendarAppModule
#endif

@available(iOS 17.0, macOS 13.0, *)
struct CalendarWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}
