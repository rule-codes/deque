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
        .library(name: "Deque Stealing", targets: ["Deque Stealing"]),
    ],
    traits: [
        .trait(name: "Stealing", description: "Queue<E>.DoubleEnded.Stealing, the work-stealing deque")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/cpu",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/queue",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Ring", "Sharing"]),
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
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Deque",
            dependencies: [
                .product(name: "Affine", package: "affine"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Queue", package: "queue"),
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
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ]
        ),
        .target(
            name: "Deque Stealing",
            dependencies: [
                .target(name: "Deque"),
                .product(name: "CPU", package: "cpu", condition: .when(traits: ["Stealing"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Stealing"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["Stealing"])),
                .product(name: "Storage", package: "storage", condition: .when(traits: ["Stealing"])),
                .product(name: "Store", package: "store", condition: .when(traits: ["Stealing"])),
            ]
        ),
        .testTarget(
            name: "Deque Tests",
            dependencies: [
                .target(name: "Deque"),
                .target(name: "Deque Small"),
                .target(name: "Deque Stealing"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Queue", package: "queue"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Stealing"])),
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
