// swift-tools-version: 5.7
import PackageDescription

// Protocol-only checks run on macOS without LoopKit, UIKit or a BLE radio.
// Use the real logger and diagnostic localization source, as the App framework does.
// App products remain the framework targets in HiroSibionicsKit.xcodeproj.
let package = Package(
    name: "HiroSibionicsProtocol",
    platforms: [.macOS(.v13), .iOS("17.6")],
    products: [.library(name: "SibionicsCore", targets: ["SibionicsCore"])],
    targets: [
        .target(name: "SibionicsCore", path: "SibionicsCore/Sources/SibionicsCore",
                exclude: ["Pipeline/Vendor/NOTICE"]),
        .target(name: "SibionicsSession", dependencies: ["SibionicsCore"],
                path: "HiroSibionicsKit",
                exclude: ["Resources", "SibionicsCGMManager.swift", "SibionicsCentralTransport.swift",
                          "SibionicsState.swift", "SibionicsSensorScanner.swift"],
                sources: ["SibionicsTransport.swift", "SibionicsConnectionSession.swift",
                          "SibionicsHistoryReplay.swift", "SibionicsReadingOrder.swift",
                          "SibionicsLogger.swift", "SibionicsLocalized.swift"]),
        .testTarget(name: "SibionicsCoreTests", dependencies: ["SibionicsCore"],
                    path: "SibionicsCore/Tests/SibionicsCoreTests", resources: [.copy("Fixtures")]),
        .testTarget(name: "SibionicsSessionTests", dependencies: ["SibionicsSession", "SibionicsCore"],
                    path: "HiroSibionicsKitTests",
                    exclude: ["SibionicsCGMManagerTests.swift", "SibionicsCentralTransportTests.swift",
                              "SibionicsOnboardingViewModelTests.swift", "SibionicsPluginTests.swift",
                              "SibionicsSettingsViewModelTests.swift", "SibionicsStateTests.swift",
                              "SibionicsHistoryReplayTests.swift"],
                    // This file exercises only the transport/session state machine.
                    // HistoryReplayTests also constructs CGM managers/delegates and
                    // deliberately remains in the Xcode/LoopKit integration suite.
                    sources: ["SibionicsConnectionSessionTests.swift"])
    ]
)
