// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NepalAdvocate",
    platforms: [
        .iOS(.v16),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "NepalAdvocate",
            targets: ["NepalAdvocate"]
        ),
    ],
    targets: [
        .target(
            name: "NepalAdvocate",
            path: "Sources"
        ),
    ]
)
