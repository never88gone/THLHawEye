// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "THLEyeChartFramework",
    defaultLocalization: "zh-Hans",
    platforms: [
        .tvOS(.v17)
    ],
    products: [
        .library(
            name: "THLEyeChartFramework",
            targets: ["THLEyeChartFramework"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/never88gone/THLTVTopShelf.git", from: "2.3.0")
    ],
    targets: [
        .target(
            name: "THLEyeChartFramework",
            dependencies: [
                .product(name: "THLTVTopShelf", package: "THLTVTopShelf")
            ],
            path: "THLEyeChartFramework",
            sources: ["Sources/THLEyeChartFramework"],
            resources: [
                .process("Resources")
            ]
        )
    ]
)
