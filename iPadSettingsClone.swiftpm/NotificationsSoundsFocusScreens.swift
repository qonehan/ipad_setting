import SwiftUI

// MARK: - 알림

struct NotificationsView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                NavigationLink {
                    EmptyPlaceholderView(title: "예정된 요약")
                } label: {
                    Label("예정된 요약", systemImage: "text.badge.checkmark")
                }
            } footer: {
                Text("앱을 탭하여 알림 스타일과 옵션을 사용자화합니다.")
            }

            Section {
                ForEach(AppCatalog.apps) { app in
                    NavigationLink(value: Destination.notificationAppDetail(app.id)) {
                        AppRow(app: app, trailing: store.notificationsOn(for: app.id) ? "켜짐" : "꺼짐")
                    }
                }
            } header: {
                Text("앱 알림 스타일")
            }
        }
        .navigationTitle("알림")
    }
}

struct NotificationAppDetailView: View {
    let appID: String
    @EnvironmentObject var store: SettingsStore

    var app: InstalledApp { AppCatalog.app(id: appID) ?? AppCatalog.apps[0] }

    var body: some View {
        List {
            Section {
                Toggle("알림 허용", isOn: Binding(
                    get: { store.notificationsOn(for: appID) },
                    set: { _ in store.toggleNotification(for: appID) }
                ))
            }

            if store.notificationsOn(for: appID) {
                Section {
                    LabeledContent("배너 스타일", value: "일시적")
                    Toggle("소리", isOn: .constant(true))
                    Toggle("배지", isOn: .constant(true))
                } header: {
                    Text("알림 스타일")
                }

                Section {
                    Toggle("잠금 화면", isOn: .constant(true))
                    Toggle("알림 센터", isOn: .constant(true))
                    Toggle("배너로 표시", isOn: .constant(true))
                } header: {
                    Text("표시 위치")
                }
            }
        }
        .navigationTitle(app.name)
    }
}

// MARK: - 사운드

struct SoundsView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading) {
                    Text("효과음 및 알림 볼륨")
                    HStack {
                        Image(systemName: "speaker.fill")
                        Slider(value: $store.effectsVolume)
                        Image(systemName: "speaker.wave.3.fill")
                    }
                    .foregroundStyle(.secondary)
                }
                Toggle("버튼으로 조절", isOn: .constant(false))
            }

            Section {
                LabeledContent("잠금음", value: "기본")
                LabeledContent("메시지 톤", value: "톡톡")
                LabeledContent("메일 톤", value: "차임")
                LabeledContent("캘린더 알림음", value: "차임")
                LabeledContent("미리 알림 알림음", value: "차임")
            } header: {
                Text("사운드 및 진동 패턴")
            }

            Section {
                Toggle("키보드 클릭음", isOn: .constant(true))
            }
        }
        .navigationTitle("사운드")
    }
}

// MARK: - 집중 모드

struct FocusView: View {
    @EnvironmentObject var store: SettingsStore

    private let modes: [(key: String, title: String, icon: String, color: Color)] = [
        ("focus.doNotDisturb", "방해 금지 모드", "moon.fill", .indigo),
        ("focus.work", "업무", "briefcase.fill", .blue),
        ("focus.personal", "개인", "person.fill", .green),
        ("focus.sleep", "수면", "bed.double.fill", .purple)
    ]

    var body: some View {
        List {
            Section {
                ForEach(modes, id: \.key) { mode in
                    HStack {
                        IconBadge(icon: IconStyle(systemName: mode.icon, color: mode.color))
                        Text(mode.title)
                        Spacer()
                        Toggle("", isOn: store.binding(for: mode.key))
                            .labelsHidden()
                    }
                }
            } footer: {
                Text("집중 모드가 켜져 있으면 선택한 알림만 화면에 표시됩니다.")
            }

            Section {
                NavigationLink("집중 모드 추가…") { EmptyPlaceholderView(title: "집중 모드 추가") }
            }
        }
        .navigationTitle("집중 모드")
    }
}

// MARK: - 화면 사용 시간

struct ScreenTimeView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("오늘")
                        .font(.headline)
                    Text("3시간 42분")
                        .font(.system(size: 32, weight: .bold))
                    Text("지난주 대비 12% 감소")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }

            Section {
                ForEach(Array(AppCatalog.apps.prefix(5).enumerated()), id: \.element.id) { index, app in
                    AppRow(app: app, trailing: "\([74, 51, 38, 22, 13][index])분")
                }
            } header: {
                Text("가장 많이 사용한 항목")
            }

            Section {
                Toggle("화면 사용 시간 켜기", isOn: store.binding(for: "screenTime"))
                NavigationLink("다운타임") { EmptyPlaceholderView(title: "다운타임") }
                NavigationLink("앱 사용 제한") { EmptyPlaceholderView(title: "앱 사용 제한") }
                NavigationLink("항상 허용") { EmptyPlaceholderView(title: "항상 허용") }
                NavigationLink("콘텐츠 및 개인정보 보호 제한") { EmptyPlaceholderView(title: "콘텐츠 및 개인정보 보호 제한") }
            }
        }
        .navigationTitle("화면 사용 시간")
    }
}
