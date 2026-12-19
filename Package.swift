// swift-tools-version: 5.9
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Atlantic",
    platforms: [.iOS("16.0")],
    products: [
        .iOSApplication(
            name: "Atlantic",
            targets: ["Atlantic"],
            bundleIdentifier: "com.webrap.atlantic",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .globe),
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [.phone],
            supportedInterfaceOrientations: [.portrait]
        )
    ],
    targets: [
        .executableTarget(name: "Atlantic", path: "Sources/Atlantic")
    ]
)
