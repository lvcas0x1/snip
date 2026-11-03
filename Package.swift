// swift-tools-version:6.0
import PackageDescription

let modules = ["DesignSystem", "Settings", "Capture", "Annotation", "Pinning"]

let package = Package(
    name: "Snip",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Snip", targets: ["Snip"])
    ],
    dependencies: [
        // In-app updates. Scripts/build-app.sh embeds Sparkle.framework into the app bundle.
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.1")
    ],
    targets: modules.flatMap { name -> [Target] in
        [
            .target(name: name, swiftSettings: [.swiftLanguageMode(.v5)]),
            .testTarget(
                name: "\(name)Tests",
                dependencies: [.target(name: name)],
                swiftSettings: [.swiftLanguageMode(.v5)]
            ),
        ]
    } + [
        .executableTarget(
            name: "Snip",
            dependencies: modules.map { .target(name: $0) } + [.product(name: "Sparkle", package: "Sparkle")],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
