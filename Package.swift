// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "metal-v0-swift",
    platforms: [.macOS(.v14)],
    targets: [
        .target(
            name: "GenKernel",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .executableTarget(
            name: "MetalV0",
            dependencies: ["GenKernel"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "GenKernelTests",
            dependencies: ["GenKernel"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
