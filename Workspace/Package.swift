// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Workspace",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "Workspace", targets: ["Workspace"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "Workspace",
            dependencies: [],
            path: "Sources"
        ),
        .testTarget(
            name: "WorkspaceTests",
            dependencies: ["Workspace"],
            path: "Tests"
        )
    ]
)
