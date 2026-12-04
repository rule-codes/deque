// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "deque",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Deque", targets: ["Deque"]),
        .library(name: "Deque Small", targets: ["Deque Small"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/queue",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Ring", "Shared"]),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/affine",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Deque",
            dependencies: [
                .product(name: "Affine", package: "affine"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Buffer Shared", package: "buffer"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Allocator Protocol", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Queue Primitive", package: "queue"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ]
        ),
        .target(
            name: "Deque Small",
            dependencies: [
                .target(name: "Deque"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ]
        ),
        .testTarget(
            name: "Deque Tests",
            dependencies: [
                .target(name: "Deque"),
                .target(name: "Deque Small"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Queue Primitive", package: "queue"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Tagged", package: "tagged"),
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
