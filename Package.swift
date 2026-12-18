// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "MacNFocus",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "MacNFocusCore", targets: ["FocusTimerCore"])
    ],
    targets: [
        .target(name: "FocusTimerCore"),
        .testTarget(
            name: "FocusTimerCoreTests",
            dependencies: ["FocusTimerCore"]
        )
    ]
)
