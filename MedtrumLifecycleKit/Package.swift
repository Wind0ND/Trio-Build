// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MedtrumLifecycleKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "MedtrumLifecycleKit", targets: ["MedtrumLifecycleKit"])],
    dependencies: [.package(path: "../HiroCore")],
    targets: [
        .target(
            name: "MedtrumLifecycleKit",
            dependencies: [.product(name: "HiroCore", package: "HiroCore")],
            linkerSettings: [.linkedLibrary("sqlite3")]
        ),
        .testTarget(
            name: "MedtrumLifecycleKitTests",
            dependencies: ["MedtrumLifecycleKit"],
            linkerSettings: [.linkedLibrary("sqlite3")]
        )
    ]
)
