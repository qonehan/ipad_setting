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
        // Swift Playgrounds가 생성하는 기본 구조와 동일하게 소스를 패키지 루트에 배치
        .executableTarget(
            name: "AppModule",
            path: ".",
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
