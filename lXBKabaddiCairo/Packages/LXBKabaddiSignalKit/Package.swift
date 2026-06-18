// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "LXBKabaddiSignalKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v10_15)
    ],
    products: [
        .library(
            name: "LXBKabaddiSignalKit",
            targets: ["LXBKabaddiSignalKit"]
        )
    ],
    targets: [
        .target(name: "LXBKabaddiSignalKit")
    ]
)
