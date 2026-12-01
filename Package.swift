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

        .library(name: "Queue DoubleEnded Primitive", targets: ["Queue DoubleEnded Primitive"]),

        .library(name: "Queue DoubleEnded", targets: ["Queue DoubleEnded"]),

        .library(name: "Deque", targets: ["Deque"]),

        .library(
            name: "Queue DoubleEnded Small Primitive",
            targets: ["Queue DoubleEnded Small Primitive"]
        ),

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
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-ring",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main",
            traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]
        ),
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
            name: "Queue DoubleEnded Primitive",
            dependencies: [
                .product(name: "Queue Primitive", package: "queue"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(
                    name: "Buffer Ring Bounded Primitive",
                    package: "buffer-ring"
                ),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(
                    name: "Affine",
                    package: "affine"
                ),
                .product(name: "Storage", package: "storage"),
            ]
        ),

        .target(
            name: "Queue DoubleEnded",
            dependencies: [
                .target(name: "Queue DoubleEnded Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(
                    name: "Buffer Ring Bounded Primitive",
                    package: "buffer-ring"
                ),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(
                    name: "Affine",
                    package: "affine"
                ),
                .product(name: "Storage", package: "storage"),
            ]
        ),

        .target(
            name: "Queue DoubleEnded Small Primitive",
            dependencies: [
                .target(name: "Queue DoubleEnded Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory Small", package: "memory-allocation"),
            ]
        ),

        .target(
            name: "Deque",
            dependencies: [
                .target(name: "Queue DoubleEnded"),
                .product(name: "Queue Primitive", package: "queue"),
                .product(name: "Store", package: "store"),
                .product(name: "Buffer", package: "buffer"),
            ]
        ),

        .testTarget(
            name: "Queue DoubleEnded Tests",
            dependencies: [
                .target(name: "Deque"),
                .target(name: "Queue DoubleEnded Small Primitive"),
                .product(name: "Buffer Ring", package: "buffer-ring"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(name: "Memory Small", package: "memory-allocation"),
                .product(name: "Storage", package: "storage"),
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
