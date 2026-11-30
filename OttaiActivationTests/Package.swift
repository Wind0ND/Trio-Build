// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "OttaiActivationTests", platforms: [.macOS(.v13)], products: [], targets: [
    .target(name: "OttaiActivationCore", path: "Sources"),
    .testTarget(name: "OttaiActivationTests", dependencies: ["OttaiActivationCore"], path: "Tests")
])
