// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "xml",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "XML", targets: ["XML"]),
        .library(name: "XML Test Support", targets: ["XML Test Support"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/array",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Sharing"]),
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3987", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/stream", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "XML",
            dependencies: [
                .product(name: "Array", package: "array"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "IETF RFC 3987", package: "ietf-rfc-3987"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Stream", package: "stream"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .target(
            name: "XML Test Support",
            dependencies: [
                .target(name: "XML")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "XML Tests",
            dependencies: [
                .target(name: "XML"),
                .target(name: "XML Test Support"),
                .product(name: "Stream Test Support", package: "stream"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
