// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SafeOBuddySDK",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "SafeOBuddySDK",
            targets: ["SafeOBuddySDK"]
        )
    ],
    targets: [
        .target(
            name: "SafeOBuddySDK",
            dependencies: [],
            path: "Sources"
        ),
        .testTarget(
            name: "SafeOBuddySDKTests",
            dependencies: ["SafeOBuddySDK"],
            path: "Tests"
        )
    ]
)
