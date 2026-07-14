import SwiftUI

// MARK: - 일반

// 실제 iPadOS 18의 일반 화면과 동일한 구성 (img/IMG_0244 기준)
struct GeneralView: View {
    var body: some View {
        List {
            // 상단 흰색 카드: 큰 회색 기어 + 제목 + 설명
            Section {
                VStack(spacing: 10) {
                    IconBadge(icon: IconStyle(systemName: "gearshape.fill", color: .gray), size: 68)
                    Text("일반")
                        .font(.title.weight(.bold))
                    Text("소프트웨어 업데이트, 기기 언어, AirDrop 등 iPad에서 사용할 전반적인 설정 및 선호 사항을 관리합니다.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }

            Section {
                link("정보", icon: "ipad", color: .gray, to: .about)
                link("소프트웨어 업데이트", icon: "gear.badge", color: .gray, to: .softwareUpdate)
                link("iPad 저장 공간", icon: "internaldrive.fill", color: .gray, to: .storage)
            }

            Section {
                placeholder("AppleCare 및 보증", icon: "apple.logo", color: .white, symbolColor: .red)
            }

            Section {
                placeholder("AirDrop", icon: "dot.radiowaves.left.and.right", color: .blue)
                placeholder("AirPlay 및 연속성", icon: "airplayvideo", color: .blue)
            }

            Section {
                link("날짜 및 시간", icon: "calendar.badge.clock", color: .blue, to: .dateTime)
                link("백그라운드 앱 새로 고침", icon: "arrow.triangle.2.circlepath", color: .gray, to: .backgroundRefresh)
                placeholder("사전", icon: "character.book.closed.fill", color: .blue)
                placeholder("서체", icon: "textformat", color: .gray)
                link("언어 및 지역", icon: "globe", color: .blue, to: .languageRegion)
                placeholder("자동 완성 및 암호", icon: "key.fill", color: .gray)
                link("키보드", icon: "keyboard.fill", color: .gray, to: .keyboard)
            }

            Section {
                placeholder("TV 제공업체", icon: "tv.fill", color: Color(.darkGray))
            }

            Section {
                link("VPN 및 기기 관리", icon: "gearshape.2.fill", color: .gray, to: .vpnDeviceManagement)
            }

            Section {
                placeholder("법률 및 규제", icon: "doc.text.fill", color: .gray)
            }

            Section {
                link("iPad 전송 또는 재설정", icon: "arrow.counterclockwise", color: .gray, to: .transferReset)
                Button {
                } label: {
                    HStack(spacing: 12) {
                        IconBadge(icon: IconStyle(systemName: "power", color: .gray))
                        Text("시스템 종료")
                            .foregroundStyle(.primary)
                    }
                }
            }
        }
        .navigationTitle("일반")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func rowLabel(_ title: String, icon: String, color: Color, symbolColor: Color = .white) -> some View {
        HStack(spacing: 12) {
            IconBadge(icon: IconStyle(systemName: icon, color: color, symbolColor: symbolColor))
            Text(title)
        }
    }

    private func link(_ title: String, icon: String, color: Color, symbolColor: Color = .white, to destination: Destination) -> some View {
        NavigationLink(value: destination) {
            rowLabel(title, icon: icon, color: color, symbolColor: symbolColor)
        }
    }

    private func placeholder(_ title: String, icon: String, color: Color, symbolColor: Color = .white) -> some View {
        NavigationLink {
            EmptyPlaceholderView(title: title)
        } label: {
            rowLabel(title, icon: icon, color: color, symbolColor: symbolColor)
        }
    }
}

// 실제 iPadOS 18의 일반 > 정보 화면과 동일한 구성 (img/IMG_0245 기준, 가능한 값은 기기에서 실제로 읽음)
struct AboutView: View {
    @EnvironmentObject var store: SettingsStore
    // 실제 앱처럼 모델 번호 행을 탭하면 판매 모델 번호와 내부 모델 코드가 번갈아 표시됨
    @State private var showsModelCode = false

    var body: some View {
        List {
            Section {
                NavigationLink {
                    DeviceNameView()
                } label: {
                    LabeledContent("이름", value: store.deviceName)
                }
                NavigationLink {
                    OSVersionView()
                } label: {
                    LabeledContent("iPadOS 버전", value: DeviceInfo.systemVersionNumber)
                }
                LabeledContent("모델명", value: DeviceInfo.modelName)
                LabeledContent("모델 번호", value: showsModelCode ? DeviceInfo.modelCode : DeviceInfo.modelNumber)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showsModelCode.toggle()
                    }
                LabeledContent("일련 번호", value: DeviceInfo.serialNumber)
            }

            Section {
                NavigationLink {
                    AppleCareView()
                } label: {
                    LabeledContent("AppleCare+", value: DeviceInfo.appleCareExpiry)
                }
            }

            Section {
                LabeledContent("노래", value: "827")
                LabeledContent("비디오", value: "397")
                LabeledContent("사진", value: "4,984")
                LabeledContent("응용 프로그램", value: "56")
                LabeledContent("전체 공간", value: DeviceInfo.marketingCapacityText)
                LabeledContent("사용 가능 공간", value: DeviceInfo.availableCapacityText)
            }

            Section {
                NavigationLink("인증서 신뢰 설정") { CertificateTrustView() }
            }
        }
        .navigationTitle("정보")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 정보 하위 화면 4종

// 정보 > 이름: 실제처럼 기기 이름을 편집할 수 있는 텍스트 필드
struct DeviceNameView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                HStack {
                    TextField("이름", text: $store.deviceName)
                    if !store.deviceName.isEmpty {
                        Button {
                            store.deviceName = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Color(.systemGray3))
                        }
                        .buttonStyle(.plain)
                    }
                }
            } footer: {
                Text("iPad 이름은 iCloud, AirDrop, 개인용 핫스팟 및 컴퓨터에서 사용됩니다.")
            }
        }
        .navigationTitle("이름")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 정보 > iPadOS 버전
struct OSVersionView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(DeviceInfo.systemVersionText)
                        .font(.title3.weight(.semibold))
                    Text("이 iPad는 최신 버전의 소프트웨어를 사용하고 있습니다.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            Section {
                LabeledContent("버전", value: DeviceInfo.systemVersionNumber)
                LabeledContent("빌드", value: "22D82")
                LabeledContent("모델명", value: DeviceInfo.modelName)
            }
        }
        .navigationTitle("iPadOS 버전")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 정보 > AppleCare+
struct AppleCareView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    IconBadge(icon: IconStyle(systemName: "apple.logo", color: .white, symbolColor: .red), size: 68)
                    Text("AppleCare+")
                        .font(.title.weight(.bold))
                    Text("이 iPad는 우발적인 손상에 대한 보호 및 Apple 전문가의 우선 지원을 포함하는 AppleCare+의 보증을 받고 있습니다.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }

            Section {
                LabeledContent("제품", value: DeviceInfo.modelName)
                LabeledContent("상태", value: "활성")
                LabeledContent("만료일", value: "2027. 5. 19.")
            }

            Section {
                coverageItem("하드웨어 보증")
                coverageItem("우발적 손상 보호 (12개월마다 최대 2회)")
                coverageItem("Apple 전문가의 우선 지원")
            } header: {
                Text("포함 내용")
            }
        }
        .navigationTitle("AppleCare+")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func coverageItem(_ title: String) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
        }
    }
}

// 정보 > 인증서 신뢰 설정
struct CertificateTrustView: View {
    var body: some View {
        List {
            Section {
                LabeledContent("신뢰 저장소 버전", value: "2025022600")
                LabeledContent("신뢰 자산 버전", value: "1050")
            } footer: {
                Text("활성화된 전체 신뢰 인증서에 관해 자세히 알아보십시오.")
            }
        }
        .navigationTitle("인증서 신뢰 설정")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SoftwareUpdateView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    // 실제 iPadOS 버전 표시
                    Text(DeviceInfo.systemVersionText)
                        .font(.title3.weight(.semibold))
                    Text("사용 중인 소프트웨어가 최신 버전입니다.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            Section {
                Toggle("자동 업데이트", isOn: .constant(true))
            }
        }
        .navigationTitle("소프트웨어 업데이트")
    }
}

struct StorageView: View {
    // 데모용 앱별 용량 (렌더링마다 바뀌지 않도록 고정값)
    private let appSizes = ["8.42GB", "5.87GB", "3.19GB", "2.64GB", "1.98GB", "1.21GB"]

    var body: some View {
        // 실제 볼륨에서 읽어온 사용량
        let used = DeviceInfo.usedFraction

        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(DeviceInfo.usedCapacityText) / \(DeviceInfo.marketingCapacityText) 사용됨")
                        .font(.subheadline.weight(.semibold))
                    GeometryReader { proxy in
                        HStack(spacing: 2) {
                            Color.red.frame(width: proxy.size.width * used * 0.45)
                            Color.orange.frame(width: proxy.size.width * used * 0.3)
                            Color(.systemGray).frame(width: proxy.size.width * used * 0.25)
                            Color(.systemGray5)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                    .frame(height: 16)
                    HStack(spacing: 12) {
                        legend(color: .red, label: "앱")
                        legend(color: .orange, label: "미디어")
                        legend(color: Color(.systemGray), label: "시스템 데이터")
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            Section {
                Toggle("사용하지 않는 앱 정리", isOn: .constant(false))
            } header: {
                Text("추천")
            } footer: {
                Text("저장 공간이 부족할 때 사용하지 않는 앱을 자동으로 정리합니다. 앱을 다시 설치하면 문서 및 데이터가 복원됩니다.")
            }
            Section {
                ForEach(Array(AppCatalog.apps.prefix(6).enumerated()), id: \.element.id) { index, app in
                    NavigationLink {
                        EmptyPlaceholderView(title: app.name)
                    } label: {
                        AppRow(app: app, trailing: appSizes[index])
                    }
                }
            }
        }
        .navigationTitle("iPad 저장 공간")
    }

    private func legend(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
        }
    }
}

struct BackgroundRefreshView: View {
    @EnvironmentObject var store: SettingsStore
    var body: some View {
        List {
            Section {
                Toggle("백그라운드 앱 새로고침", isOn: store.binding(for: "backgroundRefresh"))
            }
        }
        .navigationTitle("백그라운드 앱 새로고침")
    }
}

struct DateTimeView: View {
    var body: some View {
        List {
            Section {
                Toggle("24시간 표시", isOn: .constant(false))
                Toggle("자동으로 설정", isOn: .constant(true))
            }
            Section {
                LabeledContent("시간대", value: "서울")
            }
        }
        .navigationTitle("날짜 및 시간")
    }
}

struct KeyboardView: View {
    @EnvironmentObject var store: SettingsStore
    var body: some View {
        List {
            Section {
                NavigationLink("키보드") { EmptyPlaceholderView(title: "키보드 목록") }
                NavigationLink("텍스트 대체") { EmptyPlaceholderView(title: "텍스트 대체") }
            }
            Section {
                Toggle("대문자 자동 사용", isOn: store.binding(for: "keyboard.autoCapitalize"))
                Toggle("자동 고침", isOn: store.binding(for: "keyboard.autoCorrect"))
                Toggle("맞춤법 검사", isOn: store.binding(for: "keyboard.checkSpelling"))
                Toggle("스마트 구두점", isOn: store.binding(for: "keyboard.smartPunctuation"))
                Toggle("트랙패드로 떠 있는 키보드 사용", isOn: store.binding(for: "keyboard.floating"))
            }
        }
        .navigationTitle("키보드")
    }
}

struct LanguageRegionView: View {
    var body: some View {
        List {
            Section {
                LabeledContent("iPad 언어", value: "한국어")
                LabeledContent("지역", value: "대한민국")
            }
            Section {
                LabeledContent("달력", value: "그레고리력")
                LabeledContent("온도 단위", value: "섭씨")
            }
        }
        .navigationTitle("언어 및 지역")
    }
}

struct AutoLockView: View {
    @EnvironmentObject var store: SettingsStore
    private let options = ["1분", "2분", "5분", "10분", "15분", "안 함"]

    var body: some View {
        List {
            Section {
                ForEach(options, id: \.self) { option in
                    Button {
                        store.autoLockMinutes = option
                    } label: {
                        HStack {
                            Text(option).foregroundStyle(.primary)
                            Spacer()
                            if store.autoLockMinutes == option {
                                Image(systemName: "checkmark").foregroundStyle(.blue)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("자동 잠금")
    }
}

struct HandoffView: View {
    @EnvironmentObject var store: SettingsStore
    var body: some View {
        List {
            Section {
                Toggle("핸드오프", isOn: store.binding(for: "handoff"))
            } footer: {
                Text("가까운 Apple 기기에서 사용하던 앱을 이어서 사용할 수 있습니다.")
            }
        }
        .navigationTitle("핸드오프")
    }
}

struct VPNDeviceManagementView: View {
    var body: some View {
        List {
            Section {
                Text("설치된 프로파일이 없습니다.")
                    .foregroundStyle(.secondary)
            } header: {
                Text("VPN")
            }
            Section {
                Text("등록된 기기 관리 프로파일이 없습니다.")
                    .foregroundStyle(.secondary)
            } header: {
                Text("기기 관리")
            }
        }
        .navigationTitle("VPN 및 기기 관리")
    }
}

struct TransferResetView: View {
    var body: some View {
        List {
            Section {
                NavigationLink("모든 콘텐츠 및 설정 지우기") { EmptyPlaceholderView(title: "모든 콘텐츠 및 설정 지우기") }
            }
            Section {
                NavigationLink("설정 재설정") { EmptyPlaceholderView(title: "설정 재설정") }
            }
        }
        .navigationTitle("iPad 전송 또는 재설정")
    }
}

// MARK: - 기타 최상위 화면

struct ProfileView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            // 실제 Apple 계정 페이지처럼 큰 아바타 + 이름 + 이메일 헤더
            Section {
                VStack(spacing: 8) {
                    InitialsAvatar(size: 90)
                    Text(UserProfile.name)
                        .font(.title2.weight(.semibold))
                    Text(UserProfile.email)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section {
                profileLink("개인정보", icon: "person.text.rectangle.fill", color: .gray)
                profileLink("로그인 및 보안", icon: "person.badge.key.fill", color: .gray)
                profileLink("결제 및 배송", icon: "creditcard.fill", color: .gray, trailing: "카카오페이")
                profileLink("구독", icon: "arrow.clockwise.circle.fill", color: .gray)
            }

            Section {
                profileLink("iCloud", icon: "icloud.fill", color: .blue, trailing: "200GB")
                profileLink("가족", icon: "figure.2.and.child.holdinghands", color: .orange, trailing: "설정")
                profileLink("나의 찾기", icon: "location.fill", color: .green)
                profileLink("미디어 및 구입 항목", icon: "apple.logo", color: .blue)
                profileLink("Apple로 로그인", icon: "apple.logo", color: .black)
            }

            // 실제 계정 페이지 하단의 기기 목록 (첫 번째는 이 기기의 실제 정보)
            Section {
                deviceRow(store.deviceName, subtitle: "이 iPad Air", symbol: "ipad")
                deviceRow("DESKTOP-BIQVC67", subtitle: "Windows", symbol: "pc")
                deviceRow("iPhone_", subtitle: "iPhone 14 Pro", symbol: "iphone")
                deviceRow("\(UserProfile.name)의 iPad", subtitle: "iPad", symbol: "ipad")
                deviceRow("\(UserProfile.name)의 MacBook Pro", subtitle: "MacBook Pro 16″", symbol: "macbook")
            }

            Section {
                NavigationLink {
                    EmptyPlaceholderView(title: "연락처 키 확인")
                } label: {
                    LabeledContent("연락처 키 확인", value: "끔")
                }
            }

            Section {
                Button("로그아웃", role: .destructive) {}
                    .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Apple 계정")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func profileLink(_ title: String, icon: String, color: Color, trailing: String? = nil) -> some View {
        NavigationLink {
            EmptyPlaceholderView(title: title)
        } label: {
            HStack(spacing: 12) {
                IconBadge(icon: IconStyle(systemName: icon, color: color), size: 28)
                Text(title)
                Spacer()
                if let trailing {
                    Text(trailing)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func deviceRow(_ name: String, subtitle: String, symbol: String) -> some View {
        NavigationLink {
            EmptyPlaceholderView(title: name)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(.primary)
                    .frame(width: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct ControlCenterView: View {
    var body: some View {
        List {
            Section {
                Toggle("Wi-Fi에서 제어 센터 접근", isOn: .constant(true))
            }
            Section {
                ForEach(["Wi-Fi", "밝기", "음량", "화면 회전 잠금", "재생 중"], id: \.self) { item in
                    HStack {
                        Image(systemName: "line.3.horizontal")
                            .foregroundStyle(.secondary)
                        Text(item)
                        Spacer()
                        Image(systemName: "minus.circle.fill")
                            .foregroundStyle(.red)
                    }
                }
            } header: {
                Text("포함된 항목")
            }
        }
        .navigationTitle("제어 센터")
    }
}

struct SiriSearchView: View {
    var body: some View {
        List {
            Section {
                Toggle("\"Siri야\" 듣기", isOn: .constant(true))
                Toggle("잠긴 상태에서 Siri 허용", isOn: .constant(true))
            }
            Section {
                ForEach(AppCatalog.apps.prefix(6)) { app in
                    HStack {
                        AppRow(app: app)
                    }
                }
            } header: {
                Text("앱에서 제안 사항 표시")
            }
        }
        .navigationTitle("Apple Intelligence 및 Siri")
    }
}
