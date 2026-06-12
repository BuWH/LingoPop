// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "LingoPop",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "LingoPop",
            path: "LingoPop",
            exclude: [
                "Resources/Info.plist",
                "Resources/LingoPop.entitlements",
            ]
        ),
    ]
)
