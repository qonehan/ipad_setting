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
            path: "Sources/AppModule",
            resources: [
                // Playgrounds의 SwiftPM은 미선언 리소스를 오류로 처리하므로 명시적으로 선언
                .process("Assets.xcassets")
            ]
        )
    ]
)
