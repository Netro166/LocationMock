// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "LocationMock",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "LocationMock", type: .dynamic, targets: ["LocationMock"])
    ],
    targets: [
        .target(name: "LocationMock")
    ]
)
