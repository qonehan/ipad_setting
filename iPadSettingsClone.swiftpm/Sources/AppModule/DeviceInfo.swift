import SwiftUI
import UIKit

// MARK: - 프로필에 표시되는 사용자 정보 (여기 값만 바꾸면 앱 전체에 반영됨)

enum UserProfile {
    static let name = "한규원"
    static let email = "kyuwonhan04@gmail.com"
    static let initials = "규원"
}

// MARK: - 실행 중인 실제 기기에서 읽어오는 정보

enum DeviceInfo {
    // 기기 이름 (예: "iPad")
    static var deviceName: String {
        UIDevice.current.name
    }

    static var systemVersionText: String {
        "iPadOS \(UIDevice.current.systemVersion)"
    }

    // 숫자만 (예: "18.5")
    static var systemVersionNumber: String {
        UIDevice.current.systemVersion
    }

    // "iPad14,3" 같은 하드웨어 식별자
    static var machineIdentifier: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafeBytes(of: &systemInfo.machine) { buffer in
            let bytes = buffer.prefix(while: { $0 != 0 })
            return String(decoding: bytes, as: UTF8.self)
        }
    }

    // 실제 정보 화면처럼 영문 마케팅 모델명으로 표기
    private static let modelMap: [String: String] = [
        "iPad7,11": "iPad (7th generation)", "iPad7,12": "iPad (7th generation)",
        "iPad8,1": "iPad Pro 11-inch", "iPad8,2": "iPad Pro 11-inch",
        "iPad8,3": "iPad Pro 11-inch", "iPad8,4": "iPad Pro 11-inch",
        "iPad8,5": "iPad Pro 12.9-inch (3rd generation)", "iPad8,6": "iPad Pro 12.9-inch (3rd generation)",
        "iPad8,7": "iPad Pro 12.9-inch (3rd generation)", "iPad8,8": "iPad Pro 12.9-inch (3rd generation)",
        "iPad8,9": "iPad Pro 11-inch (2nd generation)", "iPad8,10": "iPad Pro 11-inch (2nd generation)",
        "iPad8,11": "iPad Pro 12.9-inch (4th generation)", "iPad8,12": "iPad Pro 12.9-inch (4th generation)",
        "iPad11,1": "iPad mini (5th generation)", "iPad11,2": "iPad mini (5th generation)",
        "iPad11,3": "iPad Air (3rd generation)", "iPad11,4": "iPad Air (3rd generation)",
        "iPad11,6": "iPad (8th generation)", "iPad11,7": "iPad (8th generation)",
        "iPad12,1": "iPad (9th generation)", "iPad12,2": "iPad (9th generation)",
        "iPad13,1": "iPad Air (4th generation)", "iPad13,2": "iPad Air (4th generation)",
        "iPad13,4": "iPad Pro 11-inch (3rd generation)", "iPad13,5": "iPad Pro 11-inch (3rd generation)",
        "iPad13,6": "iPad Pro 11-inch (3rd generation)", "iPad13,7": "iPad Pro 11-inch (3rd generation)",
        "iPad13,8": "iPad Pro 12.9-inch (5th generation)", "iPad13,9": "iPad Pro 12.9-inch (5th generation)",
        "iPad13,10": "iPad Pro 12.9-inch (5th generation)", "iPad13,11": "iPad Pro 12.9-inch (5th generation)",
        "iPad13,16": "iPad Air (5th generation)", "iPad13,17": "iPad Air (5th generation)",
        "iPad13,18": "iPad (10th generation)", "iPad13,19": "iPad (10th generation)",
        "iPad14,1": "iPad mini (6th generation)", "iPad14,2": "iPad mini (6th generation)",
        "iPad14,3": "iPad Pro 11-inch (4th generation)", "iPad14,4": "iPad Pro 11-inch (4th generation)",
        "iPad14,5": "iPad Pro 12.9-inch (6th generation)", "iPad14,6": "iPad Pro 12.9-inch (6th generation)",
        "iPad14,8": "iPad Air 11-inch (M2)", "iPad14,9": "iPad Air 11-inch (M2)",
        "iPad14,10": "iPad Air 13-inch (M2)", "iPad14,11": "iPad Air 13-inch (M2)",
        "iPad15,3": "iPad Air 11-inch (M3)", "iPad15,4": "iPad Air 11-inch (M3)",
        "iPad15,5": "iPad Air 13-inch (M3)", "iPad15,6": "iPad Air 13-inch (M3)",
        "iPad15,7": "iPad (A16)", "iPad15,8": "iPad (A16)",
        "iPad16,1": "iPad mini (A17 Pro)", "iPad16,2": "iPad mini (A17 Pro)",
        "iPad16,3": "iPad Pro 11-inch (M4)", "iPad16,4": "iPad Pro 11-inch (M4)",
        "iPad16,5": "iPad Pro 13-inch (M4)", "iPad16,6": "iPad Pro 13-inch (M4)",
        "arm64": "시뮬레이터", "x86_64": "시뮬레이터"
    ]

    // MARK: 시스템이 앱에 공개하지 않아 실제 기기에서 옮겨 적은 값들 (스크린샷 기준)

    static let modelNumber = "MCG24KH/A"
    static let modelCode = "A3267"   // 모델 번호 행을 탭하면 번갈아 표시
    static let serialNumber = "H6F2C67770"
    static let appleCareExpiry = "만료일: 2027. 5. 19."
    static let carrier = "iPad 62.0"
    static let wifiAddress = "98:1C:A2:26:D8:37"
    static let bluetoothAddress = "98:1C:A2:2D:82:DC"
    static let imei = "35 724183 506107 7"
    static let modemFirmware = "2.40.05"
    static let eid = "89049032007408888700207285764067"

    static var modelName: String {
        modelMap[machineIdentifier] ?? UIDevice.current.model
    }

    // MARK: 저장 공간 (실제 볼륨 값)

    private static var volumeURL: URL {
        URL(fileURLWithPath: NSHomeDirectory())
    }

    static var totalCapacityBytes: Int64 {
        let value = try? volumeURL.resourceValues(forKeys: [.volumeTotalCapacityKey])
        return Int64(value?.volumeTotalCapacity ?? 0)
    }

    static var availableCapacityBytes: Int64 {
        let value = try? volumeURL.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        return value?.volumeAvailableCapacityForImportantUsage ?? 0
    }

    // 실제 볼륨 크기를 판매 용량(64GB/128GB/…)으로 올림해 표시
    static var marketingCapacityText: String {
        let gb = Double(totalCapacityBytes) / 1_000_000_000
        let steps: [Int] = [32, 64, 128, 256, 512, 1024, 2048]
        let marketing = steps.first(where: { Double($0) >= gb }) ?? Int(gb.rounded(.up))
        return marketing >= 1024 ? "\(marketing / 1024)TB" : "\(marketing)GB"
    }

    static func gbText(_ bytes: Int64) -> String {
        String(format: "%.1fGB", Double(bytes) / 1_000_000_000)
    }

    static var availableCapacityText: String {
        gbText(availableCapacityBytes)
    }

    static var usedCapacityText: String {
        gbText(max(totalCapacityBytes - availableCapacityBytes, 0))
    }

    // 0.0 ~ 1.0
    static var usedFraction: Double {
        guard totalCapacityBytes > 0 else { return 0.4 }
        return Double(totalCapacityBytes - availableCapacityBytes) / Double(totalCapacityBytes)
    }

    // MARK: 배터리 (실제 값, 시뮬레이터 등 알 수 없을 때는 82%)

    static var batteryPercent: Int {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        guard level >= 0 else { return 82 }
        return Int((level * 100).rounded())
    }

    static var batteryStateText: String {
        UIDevice.current.isBatteryMonitoringEnabled = true
        switch UIDevice.current.batteryState {
        case .charging: return "충전 중"
        case .full: return "충전 완료"
        default: return "배터리 사용 중"
        }
    }
}
