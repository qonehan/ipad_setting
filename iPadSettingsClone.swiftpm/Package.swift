// swift-tools-version: 5.8

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "iPadSettingsClone",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .iOSApplication(
            name: "설정",
            targets: ["AppModule"],
            bundleIdentifier: "com.example.iPadSettingsClone",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .asset("AppIcon"),
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .portraitUpsideDown,
                .landscapeRight,
                .landscapeLeft
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "Sources/AppModule"
        )
    ]
)
