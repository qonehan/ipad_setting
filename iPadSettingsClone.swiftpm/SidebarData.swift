import SwiftUI

// 실제 iPadOS 18 설정 사이드바와 동일한 구성 (스크린샷 img/IMG_0244~0246 기준)
enum SettingsData {
    static let sections: [SettingsSection] = [
        // 프로필 배너 + 백업 알림
        SettingsSection(items: [
            SettingsRowItem(destination: .profile, isProfileBanner: true),
            SettingsRowItem(title: "iPad 백업 안 됨", badgeCount: 1)
        ]),

        // 연결 + 배터리
        SettingsSection(items: [
            SettingsRowItem(
                icon: IconStyle(systemName: "airplane", color: .orange),
                title: "에어플레인 모드",
                isToggle: true, toggleKey: "airplane"
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "wifi", color: .blue),
                title: "Wi-Fi",
                trailingText: "연결 안 됨",
                destination: .wifi
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "bluetooth", color: .blue, kind: .bluetooth),
                title: "Bluetooth",
                trailingText: "켬",
                destination: .bluetooth
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "battery", color: .green, kind: .battery),
                title: "배터리",
                destination: .battery
            )
        ]),

        // 일반 ~ Apple Pencil (iPadOS 18 순서)
        SettingsSection(items: [
            SettingsRowItem(
                icon: IconStyle(systemName: "gearshape.fill", color: .gray),
                title: "일반",
                destination: .general
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "accessibility", color: .blue),
                title: "손쉬운 사용",
                destination: .accessibility
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "magnifyingglass", color: .gray),
                title: "검색",
                destination: .searchSettings
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "sun.max.fill", color: .blue),
                title: "디스플레이 및 밝기",
                destination: .display
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "rectangle.on.rectangle", color: .blue),
                title: "멀티태스킹 및 제스처",
                destination: .multitasking
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "photo.fill", color: .cyan),
                title: "배경화면",
                destination: .wallpaper
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "switch.2", color: .gray),
                title: "제어 센터",
                destination: .controlCenter
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "camera.fill", color: .gray),
                title: "카메라",
                destination: .appDetail("camera")
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "square.grid.3x3.fill", color: .blue),
                title: "홈 화면 및 앱 보관함",
                destination: .homeScreen
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "sparkles", color: .purple, kind: .intelligence),
                title: "Apple Intelligence 및 Siri",
                destination: .siriSearch
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "pencil.tip", color: .gray),
                title: "Apple Pencil",
                destination: .pencil
            )
        ]),

        // 알림 ~ 화면 사용 시간
        SettingsSection(items: [
            SettingsRowItem(
                icon: IconStyle(systemName: "bell.badge.fill", color: .red),
                title: "알림",
                destination: .notifications
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "speaker.wave.2.fill", color: .red),
                title: "사운드",
                destination: .sounds
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "moon.fill", color: .indigo),
                title: "집중 모드",
                trailingText: "꺼짐",
                destination: .focus
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "hourglass", color: .indigo),
                title: "화면 사용 시간",
                destination: .screenTime
            )
        ]),

        // 보안
        SettingsSection(items: [
            SettingsRowItem(
                icon: IconStyle(systemName: "faceid", color: .green),
                title: "Face ID 및 암호",
                destination: .faceID
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "hand.raised.fill", color: .blue),
                title: "개인정보 보호 및 보안",
                destination: .privacy
            )
        ]),

        // 스토어
        SettingsSection(items: [
            SettingsRowItem(
                icon: IconStyle(systemName: "apple.logo", color: .blue),
                title: "App Store",
                destination: .appStore
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "wallet.pass.fill", color: .black),
                title: "지갑 및 Apple Pay",
                destination: .wallet
            ),
            SettingsRowItem(
                icon: IconStyle(systemName: "gamecontroller.fill", color: .black),
                title: "Game Center",
                destination: .gameCenter
            )
        ]),

        // iPadOS 18처럼 하단에 "앱" 단일 행
        SettingsSection(items: [
            SettingsRowItem(
                icon: IconStyle(systemName: "square.grid.3x3.fill", color: .indigo),
                title: "앱",
                destination: .appsList
            )
        ])
    ]
}
