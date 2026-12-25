// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TeduhCore",
    // macOS hanya dipakai agar `swift test` bisa berjalan tanpa Simulator.
    platforms: [.iOS(.v18), .watchOS(.v11), .macOS(.v15)],
    products: [.library(name: "TeduhCore", targets: ["TeduhCore"])],
    targets: [
        .target(name: "TeduhCore"),
        .testTarget(name: "TeduhCoreTests", dependencies: ["TeduhCore"]),
    ]
)
