import SwiftUI

// MARK: - 손쉬운 사용

struct AccessibilityView: View {
    @EnvironmentObject var store: SettingsStore

    private let visionItems = ["VoiceOver", "확대/축소", "디스플레이 및 텍스트 크기", "동작"]
    private let physicalItems = ["터치", "Face ID 및 주목 감지", "실제 및 가상 키보드", "Apple Pencil"]
    private let generalItems = ["단축키", "안내 접근 방식"]

    var body: some View {
        List {
            Section {
                ForEach(visionItems, id: \.self) { item in
                    NavigationLink(value: Destination.accessibilityDetail(item)) {
                        Text(item)
                    }
                }
            } header: {
                Text("시각 지원")
            }

            Section {
                ForEach(physicalItems, id: \.self) { item in
                    NavigationLink(value: Destination.accessibilityDetail(item)) {
                        Text(item)
                    }
                }
            } header: {
                Text("신체 및 운동")
            }

            Section {
                Toggle("동작 줄이기", isOn: store.binding(for: "reduceMotion"))
                Toggle("굵게 표시", isOn: store.binding(for: "boldText"))
                Toggle("버튼 모양", isOn: store.binding(for: "buttonShapes"))
                Toggle("VoiceOver", isOn: store.binding(for: "voiceOver"))
                Toggle("확대/축소", isOn: store.binding(for: "zoom"))
            } header: {
                Text("자주 사용")
            }

            Section {
                ForEach(generalItems, id: \.self) { item in
                    NavigationLink(value: Destination.accessibilityDetail(item)) {
                        Text(item)
                    }
                }
            }
        }
        .navigationTitle("손쉬운 사용")
    }
}

struct AccessibilityDetailView: View {
    let id: String
    var body: some View {
        List {
            Section {
                Text("\(id) 관련 세부 옵션의 데모 화면입니다.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(id)
    }
}

// MARK: - 개인정보 보호 및 보안

struct PrivacyView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle(isOn: store.binding(for: "locationServices")) {
                    Label("위치 서비스", systemImage: "location.fill")
                }
            }

            Section {
                ForEach(PermissionCatalog.categories) { category in
                    NavigationLink(value: Destination.permissionCategory(category.id)) {
                        HStack(spacing: 12) {
                            IconBadge(icon: category.iconStyle)
                            Text(category.name)
                        }
                    }
                }
            } header: {
                Text("권한 카테고리")
            } footer: {
                Text("각 카테고리를 탭하면 해당 권한에 접근할 수 있는 앱 목록을 확인하고 변경할 수 있습니다.")
            }

            Section {
                NavigationLink("분석 및 향상") { EmptyPlaceholderView(title: "분석 및 향상") }
                NavigationLink("Apple 광고") { EmptyPlaceholderView(title: "Apple 광고") }
            }
        }
        .navigationTitle("개인정보 보호 및 보안")
    }
}

struct PermissionCategoryDetailView: View {
    let categoryID: String
    @EnvironmentObject var store: SettingsStore

    var category: PermissionCategory {
        PermissionCatalog.categories.first { $0.id == categoryID } ?? PermissionCatalog.categories[0]
    }

    var body: some View {
        List {
            Section {
                ForEach(category.appIDs, id: \.self) { appID in
                    if let app = AppCatalog.app(id: appID) {
                        HStack {
                            AppRow(app: app)
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { store.isPermissionAllowed(category: categoryID, appID: appID) },
                                set: { _ in store.togglePermission(category: categoryID, appID: appID) }
                            ))
                            .labelsHidden()
                        }
                    }
                }
            } header: {
                Text("다음 앱에 대한 접근 허용")
            }
        }
        .navigationTitle(category.name)
    }
}

// MARK: - Face ID 및 암호

struct FaceIDView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                HStack {
                    Spacer()
                    Image(systemName: "faceid")
                        .font(.system(size: 56))
                        .foregroundStyle(.green)
                        .padding()
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }

            Section {
                Toggle("iPad 잠금 해제", isOn: store.binding(for: "faceID.unlock"))
                Toggle("iTunes 및 App Store", isOn: store.binding(for: "faceID.itunes"))
                Toggle("암호 자동 완성", isOn: store.binding(for: "faceID.passwordAutofill"))
            } header: {
                Text("Face ID 사용")
            }

            Section {
                NavigationLink("암호 변경") { EmptyPlaceholderView(title: "암호 변경") }
            }
        }
        .navigationTitle("Face ID 및 암호")
    }
}
