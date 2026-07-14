import SwiftUI

// MARK: - 디스플레이 및 밝기

struct DisplayBrightnessView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    Spacer()
                    appearanceCard(title: "라이트", isDark: false)
                    appearanceCard(title: "다크", isDark: true)
                    Spacer()
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)

                Toggle("자동", isOn: store.binding(for: "appearance.automatic"))
            } header: {
                Text("화면 모드")
            }

            Section {
                VStack(alignment: .leading) {
                    Text("밝기")
                    HStack {
                        Image(systemName: "sun.min.fill")
                        Slider(value: $store.brightness)
                            .onChange(of: store.brightness) { value in
                                // 실제 화면 밝기를 조절 (실기기에서 동작)
                                UIScreen.main.brightness = CGFloat(value)
                            }
                        Image(systemName: "sun.max.fill")
                    }
                    .foregroundStyle(.secondary)
                }
                Toggle("True Tone", isOn: store.binding(for: "trueTone"))
            } footer: {
                Text("iPad가 다양한 주변광 조건에서 색상이 일관되게 보이도록 자동으로 디스플레이를 조정합니다.")
            }

            Section {
                Toggle("자동 밝기 조절", isOn: store.binding(for: "autoBrightness"))
                Toggle("Night Shift", isOn: store.binding(for: "nightShift"))
                // 실제 iPadOS처럼 자동 잠금은 디스플레이 및 밝기에 위치
                NavigationLink(value: Destination.autoLock) {
                    LabeledContent("자동 잠금", value: store.autoLockMinutes)
                }
            }

            Section {
                VStack(alignment: .leading) {
                    Text("텍스트 크기")
                    Slider(value: $store.textSize)
                }
                Toggle("볼드체 텍스트", isOn: store.binding(for: "boldText"))
            }
        }
        .navigationTitle("디스플레이 및 밝기")
    }

    // 실제 설정 앱처럼 미니 화면 미리보기 카드 + 체크 표시
    private func appearanceCard(title: String, isDark: Bool) -> some View {
        let selected = store.isOn("darkMode") == isDark
        return Button {
            store.toggles["darkMode"] = isDark
            store.toggles["appearance.automatic"] = false
        } label: {
            VStack(spacing: 8) {
                miniPreview(isDark: isDark)
                    .frame(width: 84, height: 130)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color(.systemGray4), lineWidth: 0.5)
                    )
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(selected ? Color.blue : Color(.systemGray3))
            }
        }
        .buttonStyle(.plain)
    }

    private func miniPreview(isDark: Bool) -> some View {
        ZStack(alignment: .top) {
            (isDark ? Color.black : Color.white)
            VStack(alignment: .leading, spacing: 6) {
                Text("9:41")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(isDark ? .white : .black)
                ForEach(0..<4, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(isDark ? Color(white: 0.25) : Color(.systemGray5))
                        .frame(height: 12)
                }
            }
            .padding(10)
        }
    }
}

// MARK: - 홈 화면 및 Dock

struct HomeScreenDockView: View {
    var body: some View {
        List {
            Section {
                Picker("", selection: .constant("보기")) {
                    Text("보기").tag("보기")
                    Text("보기 및 앱 서랍").tag("보기 및 앱 서랍")
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
            } header: {
                Text("홈 화면")
            }

            Section {
                Toggle("최근 사용한 앱 표시", isOn: .constant(true))
                Toggle("추천 및 최근 사용 앱 표시", isOn: .constant(true))
            } header: {
                Text("Dock")
            }

            Section {
                Toggle("알림 배지 표시", isOn: .constant(true))
            } header: {
                Text("앱 아이콘 배지")
            }
        }
        .navigationTitle("홈 화면 및 앱 보관함")
    }
}

// MARK: - 멀티태스킹 및 제스처

struct MultitaskingView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle("여러 앱 허용", isOn: store.binding(for: "multitasking.allowMultipleApps"))
                Toggle("제스처", isOn: store.binding(for: "multitasking.gestures"))
            }
            Section {
                Toggle("Stage Manager", isOn: store.binding(for: "multitasking.stageManager"))
            } footer: {
                Text("Stage Manager를 사용하면 창을 자유롭게 겹쳐서 배치하고 전환할 수 있습니다.")
            }
        }
        .navigationTitle("멀티태스킹 및 제스처")
    }
}

// MARK: - Apple Pencil

struct ApplePencilView: View {
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        List {
            Section {
                Toggle("더블 탭", isOn: store.binding(for: "pencil.doubleTap"))
                Toggle("Scribble", isOn: store.binding(for: "pencil.scribble"))
            }
            Section {
                Text("연결된 Apple Pencil이 없습니다.")
                    .foregroundStyle(.secondary)
            } header: {
                Text("Apple Pencil")
            }
        }
        .navigationTitle("Apple Pencil")
    }
}

// MARK: - 배경화면

struct WallpaperView: View {
    private let colors: [Color] = [.blue, .purple, .pink, .orange, .green, .teal, .indigo, .yellow, .red, .mint, .cyan, .brown]

    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    wallpaperPreview(color: .blue, title: "잠금 화면")
                    wallpaperPreview(color: .indigo, title: "홈 화면")
                }
                .listRowBackground(Color.clear)
                .padding(.vertical, 6)
            }

            Section {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                    ForEach(Array(colors.enumerated()), id: \.offset) { item in
                        RoundedRectangle(cornerRadius: 10)
                            .fill(item.element.gradient)
                            .aspectRatio(9/16, contentMode: .fit)
                    }
                }
                .listRowBackground(Color.clear)
                .padding(.vertical, 6)
            } header: {
                Text("새로운 배경화면 고르기")
            }
        }
        .navigationTitle("배경화면")
    }

    private func wallpaperPreview(color: Color, title: String) -> some View {
        VStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(color.gradient)
                .aspectRatio(3/4, contentMode: .fit)
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
