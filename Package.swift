// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Afterthought",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Afterthought", targets: ["Afterthought"]),
        .library(name: "AfterthoughtCore", targets: ["AfterthoughtCore"]),
    ],
    targets: [
        .executableTarget(
            name: "Afterthought",
            dependencies: ["AfterthoughtCore"]
        ),
        .target(
            name: "AfterthoughtCore"
        ),
        .testTarget(
            name: "AfterthoughtCoreTests",
            dependencies: ["AfterthoughtCore"]
        ),
    ]
)
