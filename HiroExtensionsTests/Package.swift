// swift-tools-version: 5.9
import PackageDescription

let package = Package(name: "HiroExtensionsTests", platforms: [.macOS(.v13)], targets: [
    .target(name: "HiroExtensionPolicy", path: "Sources"),
    .testTarget(name: "HiroExtensionPolicyTests", dependencies: ["HiroExtensionPolicy"], path: "Tests")
])
