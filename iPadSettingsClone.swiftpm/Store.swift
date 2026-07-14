import SwiftUI
import UIKit
import Combine

final class SettingsStore: ObservableObject {
    // MARK: 검색

    @Published var searchText: String = ""

    // MARK: 켜고 끄는 값들

    @Published var toggles: [String: Bool] = [
        "airplane": false,
        "wifi": true,
        "bluetooth": true,
        "cellular": false,
        "hotspot": false,
        "hotspot.allowOthers": true,
        "focus": false,
        "focus.doNotDisturb": false,
        "focus.work": false,
        "focus.personal": false,
        "focus.sleep": false,
        "screenTime": true,
        "screenTime.downtime": false,
        "trueTone": true,
        "nightShift": false,
        "autoBrightness": true,
        "darkMode": false,
        "appearance.automatic": false,
        "lowPowerMode": false,
        "battery.showPercentage": true,
        "search.suggestions": true,
        "search.recents": true,
        "reduceMotion": false,
        "boldText": false,
        "voiceOver": false,
        "zoom": false,
        "buttonShapes": false,
        "backgroundRefresh": true,
        "handoff": true,
        "keyboard.autoCapitalize": true,
        "keyboard.autoCorrect": true,
        "keyboard.checkSpelling": true,
        "keyboard.smartPunctuation": true,
        "keyboard.floating": false,
        "locationServices": true,
        "faceID.unlock": true,
        "faceID.itunes": true,
        "faceID.passwordAutofill": true,
        "gameCenter": true,
        "appStore.appUpdates": true,
        "appStore.appDownloads": false,
        "appStore.inAppRatings": true,
        "pencil.doubleTap": true,
        "pencil.scribble": true,
        "multitasking.allowMultipleApps": true,
        "multitasking.gestures": true,
        "multitasking.stageManager": false
    ]

    func binding(for key: String) -> Binding<Bool> {
        Binding(
            get: { self.toggles[key] ?? false },
            set: { self.toggles[key] = $0 }
        )
    }

    func isOn(_ key: String) -> Bool {
        toggles[key] ?? false
    }

    // MARK: 슬라이더류

    // 실행 중인 기기의 실제 화면 밝기에서 시작
    @Published var brightness: Double = Double(UIScreen.main.brightness)
    @Published var textSize: Double = 0.4
    @Published var effectsVolume: Double = 0.6

    // MARK: 선택 값

    @Published var autoLockMinutes: String = "5분"

    // 일반 > 정보 > 이름에서 편집 가능한 기기 이름 (실제 기기 이름에서 시작)
    @Published var deviceName: String = DeviceInfo.deviceName

    // 라이트/다크 카드 및 "자동" 토글로 결정되는 화면 모드
    var preferredColorScheme: ColorScheme? {
        if isOn("appearance.automatic") { return nil }
        return isOn("darkMode") ? .dark : .light
    }

    // MARK: Bluetooth 목데이터

    // img/unnamed.png의 실제 기기 목록과 동일
    @Published var bluetoothDevices: [BluetoothDevice] = [
        BluetoothDevice(name: "AirPods Pro", icon: "airpodspro", connected: false),
        BluetoothDevice(name: "Apple Pencil Pro", icon: "pencil.tip", connected: false),
        BluetoothDevice(name: "Bose Mini II SoundLink", icon: "hifispeaker.fill", connected: false),
        BluetoothDevice(name: "Dorothy's AirPods #2 - Find My", icon: "airpodspro", connected: false)
    ]

    // MARK: 알림 앱별 on/off

    @Published var notificationEnabledApps: Set<String> = Set(AppCatalog.apps.map(\.id))

    func notificationsOn(for appID: String) -> Bool {
        notificationEnabledApps.contains(appID)
    }

    func toggleNotification(for appID: String) {
        if notificationEnabledApps.contains(appID) {
            notificationEnabledApps.remove(appID)
        } else {
            notificationEnabledApps.insert(appID)
        }
    }

    // MARK: 개인정보 보호 권한별 앱 허용 상태

    @Published var permissionAllowedApps: Set<String> = Set(
        PermissionCatalog.categories.flatMap { category in
            category.appIDs.map { "\(category.id).\($0)" }
        }
    )

    func permissionKey(category: String, appID: String) -> String {
        "\(category).\(appID)"
    }

    func isPermissionAllowed(category: String, appID: String) -> Bool {
        permissionAllowedApps.contains(permissionKey(category: category, appID: appID))
    }

    func togglePermission(category: String, appID: String) {
        let key = permissionKey(category: category, appID: appID)
        if permissionAllowedApps.contains(key) {
            permissionAllowedApps.remove(key)
        } else {
            permissionAllowedApps.insert(key)
        }
    }
}
