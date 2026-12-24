// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GermanGuide",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "GermanGuide", targets: ["GermanGuide"])],
    targets: [
        .executableTarget(name: "GermanGuide", resources: [.process("Resources")]),
        .testTarget(name: "GermanGuideTests", dependencies: ["GermanGuide"])
    ],
    swiftLanguageModes: [.v6]
)
