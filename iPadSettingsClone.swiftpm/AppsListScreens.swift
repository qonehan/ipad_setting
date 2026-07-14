import SwiftUI

// MARK: - 사이드바 하단 "앱" 목록에서 각 앱을 탭했을 때 보여주는 공용 상세 화면
// 실제 설정 앱처럼 앱 아이콘/이름 헤더 + 알림/위치 정보/셀룰러 데이터 등 공통 항목과
// 앱별로 조금씩 다른 항목을 함께 보여준다.

// iPadOS 18의 사이드바 하단 "앱" 행을 눌렀을 때 나오는 앱 목록 화면
struct AppsListView: View {
    var body: some View {
        List {
            Section {
                ForEach(AppCatalog.apps) { app in
                    NavigationLink(value: Destination.appDetail(app.id)) {
                        AppRow(app: app)
                    }
                }
            }
        }
        .navigationTitle("앱")
    }
}

// 사이드바 "검색" 항목 화면
struct SearchSettingsView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle("제안 표시", isOn: store.binding(for: "search.suggestions"))
                Toggle("최근 항목 표시", isOn: store.binding(for: "search.recents"))
            } footer: {
                Text("검색할 때 Siri가 제안한 앱, 연락처 및 콘텐츠가 표시됩니다.")
            }

            Section {
                ForEach(AppCatalog.apps.prefix(8)) { app in
                    NavigationLink(value: Destination.appDetail(app.id)) {
                        AppRow(app: app)
                    }
                }
            } header: {
                Text("앱별 검색 설정")
            }
        }
        .navigationTitle("검색")
    }
}

struct AppDetailView: View {
    let appID: String
    @EnvironmentObject var store: SettingsStore

    var app: InstalledApp { AppCatalog.app(id: appID) ?? AppCatalog.apps[0] }

    private var relevantPermissionCategories: [PermissionCategory] {
        PermissionCatalog.categories.filter { $0.appIDs.contains(appID) }
    }

    var body: some View {
        List {
            DetailHeader(icon: IconStyle(systemName: app.icon, color: app.color), title: app.name)

            Section {
                NavigationLink(value: Destination.notificationAppDetail(appID)) {
                    Label {
                        Text("알림")
                    } icon: {
                        IconBadge(icon: IconStyle(systemName: "bell.badge.fill", color: .red), size: 26)
                    }
                }
                Toggle(isOn: .constant(true)) {
                    Label {
                        Text("백그라운드 앱 새로고침")
                    } icon: {
                        IconBadge(icon: IconStyle(systemName: "arrow.triangle.2.circlepath", color: .blue), size: 26)
                    }
                }
            }

            if !relevantPermissionCategories.isEmpty {
                Section {
                    ForEach(relevantPermissionCategories) { category in
                        NavigationLink(value: Destination.permissionCategory(category.id)) {
                            HStack {
                                IconBadge(icon: category.iconStyle, size: 26)
                                Text(category.name)
                                Spacer()
                                Text(store.isPermissionAllowed(category: category.id, appID: appID) ? "허용됨" : "허용 안 됨")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("허용")
                }
            }

            Section {
                ForEach(extraOptions(for: appID), id: \.self) { option in
                    NavigationLink(option) { EmptyPlaceholderView(title: option) }
                }
            } header: {
                Text("\(app.name) 설정")
            }
        }
        .navigationTitle(app.name)
    }

    private func extraOptions(for id: String) -> [String] {
        switch id {
        case "safari": return ["검색 엔진", "차단 및 필터링", "개인정보 보호 및 보안", "즐겨찾기"]
        case "messages": return ["iMessage", "보낸 사람 표시", "말풍선 효과"]
        case "mail": return ["계정", "밀어서 동작 바꾸기", "서명"]
        case "camera": return ["격자", "타이머 모드 유지", "사진 캡처"]
        case "maps": return ["측정 단위", "탐색 및 운전 스타일", "즐겨찾기"]
        case "music": return ["셀룰러 데이터", "동기화 라이브러리", "이퀄라이저"]
        case "photos": return ["iCloud 사진", "공유 보관함", "복사본 보관"]
        default: return ["기본값 재설정"]
        }
    }
}
