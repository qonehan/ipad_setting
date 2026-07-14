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

// 실제 iPadOS 18의 배터리 화면과 동일한 구성 (img/IMG_0249.PNG 기준)
// 통계 영역은 잠시 로딩 스피너를 보여준 뒤 오류 문구로 바뀜
struct BatteryView: View {
    @EnvironmentObject var store: SettingsStore
    @State private var statsFailed = false

    var body: some View {
        List {
            Section {
                Toggle("배터리 잔량 표시(%)", isOn: store.binding(for: "battery.showPercentage"))
                Toggle("저전력 모드", isOn: store.binding(for: "lowPowerMode"))
            } footer: {
                Text("저전력 모드에서는 iPad를 완전히 충전할 때까지 다운로드 및 메일 가져오기 등의 백그라운드 작업이 일시적으로 줄어듭니다.")
            }

            Section {
                NavigationLink {
                    EmptyPlaceholderView(title: "배터리 성능 상태")
                } label: {
                    LabeledContent("배터리 성능 상태", value: "정상")
                }
            }

            Section {
                Group {
                    if statsFailed {
                        Text("배터리 통계를 확인할 수 없음")
                            .foregroundStyle(.secondary)
                    } else {
                        ProgressView()
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 36)
            }
        }
        .navigationTitle("배터리")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // 3초 동안 로딩하는 것처럼 보이다가 오류 문구로 전환
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            withAnimation {
                statsFailed = true
            }
        }
    }
}
