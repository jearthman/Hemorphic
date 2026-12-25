// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Hemorphic",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "Hemorphic",
            targets: ["Hemorphic"]
        )
    ],
    targets: [
        .target(
            name: "Hemorphic",
            resources: [
                .copy("Generated/ClaySurface3D.metal")
            ]
        ),
        .testTarget(
            name: "HemorphicTests",
            dependencies: ["Hemorphic"]
        )
    ]
)
