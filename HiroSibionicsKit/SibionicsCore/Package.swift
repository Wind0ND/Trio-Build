// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "SibionicsCore",
    platforms: [
        .iOS("17.6"),
        .macOS(.v13),
    ],
    products: [
        // Static so a host app that links HiroSibionicsKit as a framework needs no
        // additional package product embedded at runtime.
        .library(name: "SibionicsCore", type: .static, targets: ["SibionicsCore"]),
    ],
    targets: [
        .target(
            name: "SibionicsCore",
            exclude: ["Pipeline/Vendor/NOTICE"]
        ),
        .testTarget(
            name: "SibionicsCoreTests",
            dependencies: ["SibionicsCore"],
            resources: [.copy("Fixtures")]
        ),
    ]
)
