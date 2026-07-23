// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MatisseSwift",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "MatisseSwift",
            targets: ["MatisseSwift"]
        )
    ],
    targets: [
        .target(
            name: "MatisseSwift",
            path: "Sources/MatisseSwift"
        )
    ]
)
