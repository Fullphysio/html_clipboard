// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "html_clipboard",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "html-clipboard", targets: ["html_clipboard"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "html_clipboard",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
