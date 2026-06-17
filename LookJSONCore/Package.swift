// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "LookJSONCore",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "LookJSONCore", targets: ["LookJSONCore"]),
    ],
    targets: [
        .target(name: "LookJSONCore"),
        .testTarget(
            name: "LookJSONCoreTests",
            dependencies: ["LookJSONCore"]
        ),
    ]
)