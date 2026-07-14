import SwiftUI

// MARK: - Wi-Fi

struct WiFiView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle("Wi-Fi", isOn: store.binding(for: "wifi"))
            }

            if store.isOn("wifi") {
                // 검색 중이지만 발견된 네트워크가 없는 상태
                Section {
                    NavigationLink("기타...") { EmptyPlaceholderView(title: "기타 네트워크") }
                } header: {
                    HStack(spacing: 8) {
                        Text("네트워크")
                        ProgressView()
                    }
                }

                Section {
                    NavigationLink {
                        EmptyPlaceholderView(title: "연결 요청")
                    } label: {
                        LabeledContent("연결 요청", value: "알림")
                    }
                } footer: {
                    Text("알려진 네트워크에 자동으로 연결됩니다. 사용 가능한 알려진 네트워크가 없는 경우 새로운 네트워크에 연결하기 전에 알림을 받습니다.")
                }

                Section {
                    NavigationLink {
                        EmptyPlaceholderView(title: "핫스팟 자동 연결")
                    } label: {
                        LabeledContent("핫스팟 자동 연결", value: "자동으로 묻기")
                    }
                } footer: {
                    Text("Wi-Fi 네트워크를 사용할 수 없을 때 이 기기가 근처에 있는 개인용 핫스팟을 자동으로 발견하도록 허용합니다.")
                }
            }
        }
        .navigationTitle("Wi-Fi")
    }
}

// MARK: - Bluetooth

// 실제 iPadOS 18의 Bluetooth 화면과 동일한 구성 (img/unnamed.png 기준)
struct BluetoothView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            // 상단 카드: 큰 아이콘 + 제목 + 설명(더 알아보기 링크) + 같은 카드 안의 토글
            Section {
                VStack(spacing: 10) {
                    IconBadge(icon: IconStyle(systemName: "bluetooth", color: .blue, kind: .bluetooth), size: 68)
                    Text("Bluetooth")
                        .font(.title.weight(.bold))
                    (
                        Text("음악 스트리밍, 전화 및 게임과 같은 활동에 사용할 수 있도록 액세서리에 연결합니다. ")
                        + Text("더 알아보기...")
                            .foregroundColor(.blue)
                    )
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)

                Toggle("Bluetooth", isOn: store.binding(for: "bluetooth"))
            } footer: {
                Text("이 iPad는 Bluetooth 설정이 열려 있는 동안 '\(DeviceInfo.deviceName)'(으)로 인식 가능합니다.")
            }

            if store.isOn("bluetooth") {
                Section {
                    ForEach(store.bluetoothDevices) { device in
                        deviceRow(device)
                    }
                } header: {
                    Text("나의 기기")
                }

                // 검색 중이지만 발견된 기기가 없는 상태
                Section {
                } header: {
                    HStack(spacing: 8) {
                        Text("다른 기기")
                        ProgressView()
                    }
                }
            }
        }
        .navigationTitle("Bluetooth")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func deviceRow(_ device: BluetoothDevice) -> some View {
        Button {
            toggleConnection(device)
        } label: {
            HStack {
                Text(device.name)
                    .foregroundStyle(.primary)
                Spacer()
                Text(device.connected ? "연결됨" : "연결 안 됨")
                    .foregroundStyle(.secondary)
                Image(systemName: "info.circle")
                    .foregroundStyle(.blue)
            }
        }
    }

    private func toggleConnection(_ device: BluetoothDevice) {
        if let index = store.bluetoothDevices.firstIndex(where: { $0.id == device.id }) {
            store.bluetoothDevices[index].connected.toggle()
        }
    }
}

// MARK: - 셀룰러 데이터

struct CellularView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle("셀룰러 데이터", isOn: store.binding(for: "cellular"))
            }
            Section {
                LabeledContent("데이터 통화량", value: "1.2GB")
                LabeledContent("통신사", value: "SKT")
            } header: {
                Text("이번 달 사용량")
            }
            Section {
                NavigationLink("데이터 옵션") { EmptyPlaceholderView(title: "데이터 옵션") }
                NavigationLink("SIM 정보") { EmptyPlaceholderView(title: "SIM 정보") }
            }
        }
        .navigationTitle("셀룰러 데이터")
    }
}

// MARK: - 개인용 핫스팟

struct HotspotView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle("개인용 핫스팟 허용", isOn: store.binding(for: "hotspot"))
                if store.isOn("hotspot") {
                    LabeledContent("암호", value: "••••••••")
                    Toggle("다른 사람의 연결 허용", isOn: store.binding(for: "hotspot.allowOthers"))
                }
            } footer: {
                Text("다른 기기가 이 iPad의 셀룰러 데이터 연결을 Wi-Fi, Bluetooth 또는 USB 케이블을 통해 공유하도록 허용합니다.")
            }
        }
        .navigationTitle("개인용 핫스팟")
    }
}

// MARK: - VPN

struct VPNView: View {
    var body: some View {
        List {
            Section {
                Toggle("VPN 상태", isOn: .constant(false))
            }
            Section {
                Text("구성된 VPN이 없습니다.")
                    .foregroundStyle(.secondary)
            }
            Section {
                NavigationLink("VPN 구성 추가…") { EmptyPlaceholderView(title: "VPN 구성 추가") }
            }
        }
        .navigationTitle("VPN")
    }
}

// MARK: - 아직 세부 구현이 없는 화면을 위한 자리표시자

struct EmptyPlaceholderView: View {
    let title: String

    var body: some View {
        List {
            Section {
                Text("데모 버전에서는 이 화면이 간단하게 표시됩니다.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(title)
    }
}
