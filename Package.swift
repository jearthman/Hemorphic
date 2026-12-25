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
        ),
        .executable(
            name: "HemorphicPlayground",
            targets: ["HemorphicPlayground"]
        )
    ],
    targets: [
        .target(
            name: "Hemorphic",
            resources: [
                .copy("Generated/ClaySurface3D.metal"),
                .process("Resources/Fonts")
            ]
        ),
        .executableTarget(
            name: "HemorphicPlayground",
            dependencies: ["Hemorphic"],
            path: "examples/MacPlayground"
        ),
        .testTarget(
            name: "HemorphicTests",
            dependencies: ["Hemorphic"]
        )
    ]
)
