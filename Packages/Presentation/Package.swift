// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Presentation",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "Presentation", targets: ["Presentation"]),
    ],
    dependencies: [
        .package(path: "../Domain"),
    ],
    targets: [
        .target(
            name: "Presentation",
            dependencies: ["Domain"]
        ),
        .testTarget(
            name: "PresentationTests",
            dependencies: ["Presentation", "Domain"]
        ),
    ]
)
