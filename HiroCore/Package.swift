// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HiroCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "HiroCore", targets: ["HiroCore"])
    ],
    targets: [
        .target(
            name: "HiroCore",
            linkerSettings: [.linkedLibrary("sqlite3")]
        ),
        .testTarget(
            name: "HiroCoreTests",
            dependencies: ["HiroCore"],
            linkerSettings: [.linkedLibrary("sqlite3")]
        )
    ]
)
