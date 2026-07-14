import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: SettingsStore
    // 실제 설정 앱처럼 실행 직후 "일반"이 선택된 상태로 시작
    @State private var selection: Destination? = .general

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selection)
                .navigationSplitViewColumnWidth(min: 320, ideal: 340, max: 420)
        } detail: {
            DetailColumn(selection: selection)
                // 사이드바 선택이 바뀌면 detail 쪽 push 스택을 초기화
                .id(selection)
        }
        .navigationSplitViewStyle(.balanced)
        // 디스플레이 및 밝기 > 화면 모드 선택이 앱 전체에 실제로 적용됨
        .preferredColorScheme(store.preferredColorScheme)
    }
}

private struct DetailColumn: View {
    let selection: Destination?

    var body: some View {
        NavigationStack {
            Group {
                if let selection {
                    DestinationView(destination: selection)
                } else {
                    Color(.systemGroupedBackground)
                        .ignoresSafeArea()
                }
            }
            .navigationDestination(for: Destination.self) { destination in
                DestinationView(destination: destination)
            }
        }
    }
}

struct SidebarView: View {
    @EnvironmentObject var store: SettingsStore
    @Binding var selection: Destination?

    var filteredSections: [SettingsSection] {
        let query = store.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return SettingsData.sections }
        return SettingsData.sections.compactMap { section in
            let items = section.items.filter {
                !$0.isProfileBanner && $0.title.localizedCaseInsensitiveContains(query)
            }
            guard !items.isEmpty else { return nil }
            return SettingsSection(header: section.header, footer: section.footer, items: items)
        }
    }

    var body: some View {
        List(selection: $selection) {
            ForEach(filteredSections) { section in
                Section {
                    ForEach(section.items) { item in
                        row(for: item)
                    }
                } header: {
                    if let header = section.header {
                        Text(header)
                    }
                } footer: {
                    if let footer = section.footer {
                        Text(footer)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("설정")
        .navigationBarTitleDisplayMode(.large)
        // navigationBarDrawer 배치는 NavigationSplitView 사이드바에서 UIKit 예외로
        // 앱이 즉시 종료될 수 있어 자동 배치를 사용한다 (iPad에서는 동일하게 표시됨)
        .searchable(text: $store.searchText, prompt: "검색")
    }

    @ViewBuilder
    private func row(for item: SettingsRowItem) -> some View {
        if item.isProfileBanner {
            NavigationLink(value: Destination.profile) {
                ProfileBannerRow()
            }
        } else if let badge = item.badgeCount {
            // "iPad 백업 안 됨 ①" 스타일의 빨간 배지 행
            HStack {
                Text(item.title)
                Spacer()
                Text("\(badge)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(.red))
            }
        } else if let dest = item.destination {
            NavigationLink(value: dest) {
                SettingsRow(item: item)
            }
        } else {
            SettingsRow(item: item)
        }
    }
}

@ViewBuilder
func DestinationView(destination: Destination) -> some View {
    switch destination {
    case .profile: ProfileView()
    case .wifi: WiFiView()
    case .bluetooth: BluetoothView()
    case .cellular: CellularView()
    case .hotspot: HotspotView()
    case .vpn: VPNView()
    case .notifications: NotificationsView()
    case .sounds: SoundsView()
    case .focus: FocusView()
    case .screenTime: ScreenTimeView()
    case .general: GeneralView()
    case .controlCenter: ControlCenterView()
    case .display: DisplayBrightnessView()
    case .homeScreen: HomeScreenDockView()
    case .multitasking: MultitaskingView()
    case .pencil: ApplePencilView()
    case .wallpaper: WallpaperView()
    case .siriSearch: SiriSearchView()
    case .accessibility: AccessibilityView()
    case .faceID: FaceIDView()
    case .privacy: PrivacyView()
    case .appStore: AppStoreView()
    case .wallet: WalletView()
    case .gameCenter: GameCenterView()
    case .battery: BatteryView()
    case .about: AboutView()
    case .softwareUpdate: SoftwareUpdateView()
    case .storage: StorageView()
    case .backgroundRefresh: BackgroundRefreshView()
    case .dateTime: DateTimeView()
    case .keyboard: KeyboardView()
    case .languageRegion: LanguageRegionView()
    case .autoLock: AutoLockView()
    case .handoff: HandoffView()
    case .vpnDeviceManagement: VPNDeviceManagementView()
    case .transferReset: TransferResetView()
    case .accessibilityDetail(let id): AccessibilityDetailView(id: id)
    case .permissionCategory(let id): PermissionCategoryDetailView(categoryID: id)
    case .appDetail(let id): AppDetailView(appID: id)
    case .notificationAppDetail(let id): NotificationAppDetailView(appID: id)
    case .searchSettings: SearchSettingsView()
    case .appsList: AppsListView()
    }
}
