import SwiftUI

// MARK: - App Store

struct AppStoreView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle("앱 업데이트", isOn: store.binding(for: "appStore.appUpdates"))
                Toggle("앱 다운로드", isOn: store.binding(for: "appStore.appDownloads"))
            } header: {
                Text("자동 다운로드")
            }

            Section {
                Toggle("인앱 평가 및 리뷰", isOn: store.binding(for: "appStore.inAppRatings"))
            }

            Section {
                LabeledContent("Wi-Fi 및 셀룰러 데이터", value: "항상 확인")
            } header: {
                Text("앱 다운로드")
            }
        }
        .navigationTitle("App Store")
    }
}

// MARK: - 지갑 및 Apple Pay

struct WalletView: View {
    var body: some View {
        List {
            Section {
                Text("등록된 카드가 없습니다.")
                    .foregroundStyle(.secondary)
                NavigationLink("카드 추가") { EmptyPlaceholderView(title: "카드 추가") }
            } header: {
                Text("결제 카드")
            }

            Section {
                Toggle("이중 인증", isOn: .constant(true))
            }
        }
        .navigationTitle("지갑 및 Apple Pay")
    }
}

// MARK: - Game Center

struct GameCenterView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    InitialsAvatar(size: 56)
                    VStack(alignment: .leading) {
                        Text(UserProfile.name).font(.headline)
                        Text("게임 센터 프로필 보기").font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }

            Section {
                Toggle("Game Center", isOn: store.binding(for: "gameCenter"))
            }

            Section {
                Toggle("친구의 초대 허용", isOn: .constant(true))
                Toggle("니어바이 멀티플레이어 게임", isOn: .constant(true))
            }
        }
        .navigationTitle("Game Center")
    }
}

// MARK: - 배터리

struct BatteryView: View {
    @EnvironmentObject var store: SettingsStore

    // 데모용 앱별 사용량 (렌더링마다 바뀌지 않도록 고정값)
    private let appUsage = [27, 21, 16, 9, 6]

    var body: some View {
        List {
            Section {
                HStack {
                    // 실제 배터리 잔량과 상태
                    Text("배터리 잔량")
                    Spacer()
                    Text("\(DeviceInfo.batteryPercent)%")
                        .foregroundStyle(.secondary)
                }
                LabeledContent("상태", value: DeviceInfo.batteryStateText)
                Toggle("저전력 모드", isOn: store.binding(for: "lowPowerMode"))
            } footer: {
                Text("저전력 모드는 iPad를 다시 충전할 때까지 백그라운드 활동을 일시적으로 줄입니다.")
            }

            Section {
                LabeledContent("최대 성능 용량", value: "97%")
            } header: {
                Text("배터리 성능")
            }

            Section {
                ForEach(Array(AppCatalog.apps.prefix(5).enumerated()), id: \.element.id) { index, app in
                    AppRow(app: app, trailing: "\(appUsage[index])%")
                }
            } header: {
                Text("지난 24시간 앱별 배터리 사용량")
            }
        }
        .navigationTitle("배터리")
    }
}
