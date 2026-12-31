// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VisualTweaks",
    platforms: [.iOS(.v15)],
    products: [.library(name: "VisualTweaks", type: .dynamic, targets: ["VisualTweaks"])],
    targets: [
        .target(name: "VisualTweaks"),
        .testTarget(name: "VisualTweaksTests", dependencies: ["VisualTweaks"])
    ]
)
