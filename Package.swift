// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TamaDesk",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "TamaDeskApp",
            dependencies: ["TamaDeskCore"],
            path: "Sources/TamaDeskApp"
        ),
        .target(
            name: "TamaDeskCore",
            path: "Sources/TamaDeskCore"
        ),
        .testTarget(
            name: "TamaDeskCoreTests",
            dependencies: ["TamaDeskCore"],
            path: "Tests/TamaDeskCoreTests"
        ),
    ]
)
