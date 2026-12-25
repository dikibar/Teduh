// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TeduhCore",
    // macOS hanya dipakai agar `swift test` bisa berjalan tanpa Simulator.
    platforms: [.iOS(.v18), .watchOS(.v11), .macOS(.v15)],
    // Satu produk untuk dua lapisan, jadi target Xcode cukup menautkan satu paket.
    products: [.library(name: "TeduhCore", targets: ["TeduhCore", "TeduhAplikasi"])],
    targets: [
        .target(name: "TeduhCore"),
        .target(name: "TeduhAplikasi", dependencies: ["TeduhCore"]),
        .testTarget(name: "TeduhCoreTests", dependencies: ["TeduhCore"]),
        .testTarget(name: "TeduhAplikasiTests", dependencies: ["TeduhAplikasi", "TeduhCore"]),
    ]
)
