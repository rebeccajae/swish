// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "Swish",
    platforms: [
        .macOS(.v10_15)
    ],
    products: [
        .library(
            name: "Swish",
            targets: ["Swish"]
        ),
        .library(
            name: "SwishLib",
            targets: ["SwishLib"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/apple/swift-syntax.git",
            from: "602.0.0"
        )
    ],
    targets: [
        .macro(
            name: "SwishMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Swish",
            dependencies: ["SwishMacros"]
        ),
        .target(
            name: "SwishLib",
            dependencies: ["Swish"]
        ),
        .executableTarget(
            name: "SwishClient",
            dependencies: ["Swish", "SwishLib"]
        ),
    ]
)
