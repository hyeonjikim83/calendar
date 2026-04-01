import Foundation

public struct SharedStorage: Sendable {
    public static let defaultAppGroupIdentifier = "group.com.hyeonji.calendar"

    public let appGroupIdentifier: String?
    public let fileName: String

    public init(appGroupIdentifier: String? = SharedStorage.defaultAppGroupIdentifier, fileName: String = "calendar-events.json") {
        self.appGroupIdentifier = appGroupIdentifier
        self.fileName = fileName
    }

    public var fileURL: URL {
        if let appGroupIdentifier,
           let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) {
            return containerURL.appendingPathComponent(fileName)
        }

        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return documentsURL.appendingPathComponent(fileName)
    }
}
