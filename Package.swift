// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Stopwatch",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Stopwatch", targets: ["Stopwatch"])
    ],
    targets: [
        .target(name: "StopwatchCore"),
        .executableTarget(
            name: "Stopwatch",
            dependencies: ["StopwatchCore"]
        ),
        .testTarget(
            name: "StopwatchCoreTests",
            dependencies: ["StopwatchCore"]
        )
    ]
)