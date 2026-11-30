// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HiroLoggingKit",
    products: [.library(name: "HiroLoggingKit", targets: ["HiroLoggingKit"])],
    targets: [
        .target(name: "HiroLoggingKit"),
        .testTarget(name: "HiroLoggingKitTests", dependencies: ["HiroLoggingKit"])
    ]
)
