// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CalendarScaffold",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "CalendarAppModule", targets: ["CalendarAppModule"]),
        .library(name: "CalendarWidgetModule", targets: ["CalendarWidgetModule"])
    ],
    targets: [
        .target(
            name: "CalendarAppModule",
            path: ".",
            exclude: [
                "Calendar.xcodeproj",
                "docs",
                "example",
                "project.yml",
                "App/CalendarApp.entitlements",
                "Widget",
                "App/Info.plist",
                "Tests",
                ".DS_Store"
            ],
            sources: [
                "App",
                "Core",
                "Features",
                "UI"
            ]
        ),
        .target(
            name: "CalendarWidgetModule",
            dependencies: ["CalendarAppModule"],
            path: "Widget",
            exclude: [
                "Info.plist",
                "CalendarWidgetExtension.entitlements"
            ]
        )
    ]
)
