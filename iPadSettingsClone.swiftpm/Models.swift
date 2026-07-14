import SwiftUI

// MARK: - Icon

struct IconStyle {
    enum Kind {
        case symbol         // 단색 배경 (설정 앱 기본 스타일)
        case intelligence   // Apple Intelligence 그라데이션 배경
        case bluetooth      // SF Symbols에 없는 블루투스 룬을 직접 그림
        case battery        // 실제 아이콘 모양의 가로형 배터리를 직접 그림
    }

    let systemName: String
    let color: Color
    var kind: Kind = .symbol
    var symbolColor: Color = .white   // AppleCare(흰 배경 + 빨간 사과) 같은 예외용
}

// MARK: - Navigation destinations

enum Destination: Hashable {
    case profile
    case wifi
    case bluetooth
    case cellular
    case hotspot
    case vpn
    case notifications
    case sounds
    case focus
    case screenTime
    case general
    case controlCenter
    case display
    case homeScreen
    case multitasking
    case pencil
    case wallpaper
    case siriSearch
    case accessibility
    case faceID
    case privacy
    case appStore
    case wallet
    case gameCenter
    case battery
    // General 하위
    case about
    case softwareUpdate
    case storage
    case backgroundRefresh
    case dateTime
    case keyboard
    case languageRegion
    case autoLock
    case handoff
    case vpnDeviceManagement
    case transferReset
    // 손쉬운 사용 하위 (설명만 보여주는 제네릭 화면)
    case accessibilityDetail(String)
    // 개인정보 보호 하위
    case permissionCategory(String)
    // 알림/일반 앱별 상세
    case appDetail(String)
    case notificationAppDetail(String)
    // iPadOS 18 사이드바 항목
    case searchSettings
    case appsList
}

// MARK: - Row / Section model

struct SettingsRowItem: Identifiable {
    let id = UUID()
    var icon: IconStyle = IconStyle(systemName: "gear", color: .gray)
    var title: String = ""
    var subtitle: String? = nil
    var trailingText: String? = nil
    var destination: Destination? = nil
    var isToggle: Bool = false
    var toggleKey: String? = nil
    var isProfileBanner: Bool = false
    var badgeCount: Int? = nil   // "iPad 백업 안 됨 ①" 같은 빨간 배지 행
}

struct SettingsSection: Identifiable {
    let id = UUID()
    var header: String? = nil
    var footer: String? = nil
    var items: [SettingsRowItem]
}

// MARK: - Mock domain data

struct WiFiNetwork: Identifiable {
    let id = UUID()
    let name: String
    let secured: Bool
    let signalBars: Int // 1...3
}

struct BluetoothDevice: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    var connected: Bool
}

struct InstalledApp: Identifiable {
    let id: String
    let name: String
    let icon: String
    let color: Color
}

// MARK: - App catalog (앱 목록에서 공용으로 사용)

enum AppCatalog {
    static let apps: [InstalledApp] = [
        InstalledApp(id: "safari", name: "Safari", icon: "safari.fill", color: .blue),
        InstalledApp(id: "messages", name: "메시지", icon: "message.fill", color: .green),
        InstalledApp(id: "facetime", name: "FaceTime", icon: "video.fill", color: .green),
        InstalledApp(id: "mail", name: "메일", icon: "envelope.fill", color: .blue),
        InstalledApp(id: "calendar", name: "캘린더", icon: "calendar", color: .red),
        InstalledApp(id: "photos", name: "사진", icon: "photo.fill.on.rectangle.fill", color: .purple),
        InstalledApp(id: "camera", name: "카메라", icon: "camera.fill", color: .gray),
        InstalledApp(id: "maps", name: "지도", icon: "map.fill", color: .green),
        InstalledApp(id: "reminders", name: "미리 알림", icon: "list.bullet.clipboard.fill", color: .orange),
        InstalledApp(id: "notes", name: "메모", icon: "note.text", color: .yellow),
        InstalledApp(id: "clock", name: "시계", icon: "clock.fill", color: .black),
        InstalledApp(id: "calculator", name: "계산기", icon: "plus.slash.minus", color: .gray),
        InstalledApp(id: "weather", name: "날씨", icon: "cloud.sun.fill", color: .blue),
        InstalledApp(id: "music", name: "뮤직", icon: "music.note", color: .pink),
        InstalledApp(id: "podcasts", name: "팟캐스트", icon: "mic.fill", color: .purple),
        InstalledApp(id: "tv", name: "TV", icon: "tv.fill", color: .black),
        InstalledApp(id: "files", name: "파일", icon: "folder.fill", color: .blue),
        InstalledApp(id: "freeform", name: "프리폼", icon: "scribble.variable", color: .orange),
        InstalledApp(id: "translate", name: "번역", icon: "character.bubble.fill", color: .indigo),
        InstalledApp(id: "appstore", name: "App Store", icon: "apple.logo", color: .blue),
        InstalledApp(id: "shortcuts", name: "단축어", icon: "square.stack.3d.up.fill", color: .indigo),
        InstalledApp(id: "health", name: "건강", icon: "heart.fill", color: .pink),
        InstalledApp(id: "contacts", name: "연락처", icon: "person.crop.square.fill", color: .gray),
        InstalledApp(id: "books", name: "책", icon: "books.vertical.fill", color: .orange),
        InstalledApp(id: "news", name: "뉴스", icon: "newspaper.fill", color: .red)
    ]

    static func app(id: String) -> InstalledApp? {
        apps.first { $0.id == id }
    }
}

struct PermissionCategory: Identifiable {
    let id: String
    let name: String
    let icon: String
    let color: Color
    let appIDs: [String]

    var iconStyle: IconStyle {
        IconStyle(systemName: icon, color: color, kind: id == "bluetooth" ? .bluetooth : .symbol)
    }
}

enum PermissionCatalog {
    static let categories: [PermissionCategory] = [
        PermissionCategory(id: "location", name: "위치 서비스", icon: "location.fill", color: .blue, appIDs: ["maps", "weather", "camera", "safari"]),
        PermissionCategory(id: "contacts", name: "연락처", icon: "person.crop.square.fill", color: .gray, appIDs: ["messages", "facetime", "mail"]),
        PermissionCategory(id: "camera", name: "카메라", icon: "camera.fill", color: .gray, appIDs: ["camera", "messages", "safari"]),
        PermissionCategory(id: "microphone", name: "마이크", icon: "mic.fill", color: .gray, appIDs: ["facetime", "podcasts", "translate"]),
        PermissionCategory(id: "photos", name: "사진", icon: "photo.fill.on.rectangle.fill", color: .gray, appIDs: ["messages", "notes", "files"]),
        PermissionCategory(id: "calendars", name: "캘린더", icon: "calendar", color: .gray, appIDs: ["reminders", "mail"]),
        PermissionCategory(id: "bluetooth", name: "블루투스", icon: "b.circle.fill", color: .gray, appIDs: ["music", "health"]),
        PermissionCategory(id: "notifications-perm", name: "알림", icon: "bell.badge.fill", color: .gray, appIDs: ["messages", "mail", "calendar"])
    ]
}
