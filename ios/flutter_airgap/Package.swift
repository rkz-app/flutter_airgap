// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "flutter_airgap",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "flutter-airgap", targets: ["flutter_airgap"])
    ],
    dependencies: [
        .package(url: "https://github.com/rkz-app/AirgapKit", branch: "main")
    ],
    targets: [
        .target(
            name: "flutter_airgap",
            dependencies: ["AirgapKit"]
        )
    ]
)
