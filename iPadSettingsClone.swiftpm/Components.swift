import SwiftUI

// MARK: - iOS 설정 앱 스타일 아이콘 배지

struct IconBadge: View {
    let icon: IconStyle
    var size: CGFloat = 29

    var body: some View {
        // 실제 설정 앱 아이콘은 그라데이션 없는 플랫 컬러
        background
            .frame(width: size, height: size)
            .overlay {
                switch icon.kind {
                case .bluetooth:
                    BluetoothRune()
                        .stroke(style: StrokeStyle(lineWidth: size * 0.08, lineCap: .round, lineJoin: .round))
                        .foregroundStyle(.white)
                        .frame(width: size * 0.42, height: size * 0.62)
                case .battery:
                    BatteryGlyph()
                        .frame(width: size * 0.66, height: size * 0.34)
                default:
                    Image(systemName: icon.systemName)
                        .font(.system(size: size * 0.56, weight: .medium))
                        .foregroundStyle(icon.symbolColor)
                }
            }
    }

    @ViewBuilder
    private var background: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
        switch icon.kind {
        case .symbol, .bluetooth, .battery:
            shape.fill(icon.color)
                .overlay {
                    // 흰색 배경 아이콘(AppleCare 등)은 옅은 테두리로 카드와 구분
                    if icon.color == .white {
                        shape.strokeBorder(Color(.systemGray4), lineWidth: 0.5)
                    }
                }
        case .intelligence:
            shape.fill(
                AngularGradient(
                    colors: [.blue, .purple, .pink, .orange, .cyan, .blue],
                    center: .center
                )
            )
        }
    }
}

// 블루투스 룬(ᛒ) 도형: 가운데 수직선 + 위/아래에서 교차하는 지그재그
struct BluetoothRune: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        // 수직 스템
        path.move(to: point(0.5, 0.0))
        path.addLine(to: point(0.5, 1.0))
        // 위쪽 날개: 꼭대기 → 오른쪽 위 → 왼쪽 아래
        path.move(to: point(0.5, 0.0))
        path.addLine(to: point(1.0, 0.27))
        path.addLine(to: point(0.0, 0.73))
        // 아래쪽 날개: 바닥 → 오른쪽 아래 → 왼쪽 위
        path.move(to: point(0.5, 1.0))
        path.addLine(to: point(1.0, 0.73))
        path.addLine(to: point(0.0, 0.27))
        return path
    }
}

// 가로형 배터리 글리프: 통짜 흰색 본체 + 오른쪽 단자
struct BatteryGlyph: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            HStack(spacing: w * 0.05) {
                RoundedRectangle(cornerRadius: h * 0.28, style: .continuous)
                    .fill(.white)
                RoundedRectangle(cornerRadius: w * 0.03)
                    .fill(.white)
                    .frame(width: w * 0.07, height: h * 0.45)
            }
            .frame(height: h)
        }
    }
}

// MARK: - 사이드바 / 리스트에 쓰이는 기본 행

struct SettingsRow: View {
    let item: SettingsRowItem
    @EnvironmentObject var store: SettingsStore

    var body: some View {
        HStack(spacing: 12) {
            IconBadge(icon: item.icon)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                if let subtitle = item.subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 8)
            if let trailing = item.trailingText {
                Text(trailing)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            if item.isToggle, let key = item.toggleKey {
                Toggle("", isOn: store.binding(for: key))
                    .labelsHidden()
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - 프로필(Apple ID) 배너 행

// 사진이 없는 Apple 계정처럼 회색 원 + 흰색 이니셜 모노그램
struct InitialsAvatar: View {
    var size: CGFloat = 56

    var body: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [Color(.systemGray2), Color(.systemGray)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: size, height: size)
            .overlay(
                Text(UserProfile.initials)
                    .font(.system(size: size * 0.34, weight: .medium))
                    .foregroundStyle(.white)
            )
    }
}

struct ProfileBannerRow: View {
    var body: some View {
        HStack(spacing: 14) {
            InitialsAvatar(size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(UserProfile.name)
                    .font(.title3.weight(.semibold))
                Text("Apple 계정, iCloud+ 등")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - 상세 화면 공용 헤더 (아이콘 + 큰 제목, 설정 앱 하위 페이지 상단에 자주 쓰이는 스타일)

struct DetailHeader: View {
    let icon: IconStyle
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(icon.color)
                .frame(width: 72, height: 72)
                .overlay(
                    Image(systemName: icon.systemName)
                        .font(.system(size: 34, weight: .medium))
                        .foregroundStyle(.white)
                )
            Text(title)
                .font(.title2.weight(.bold))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }
}

// MARK: - 신호 세기(Wi-Fi) 아이콘

struct WiFiSignalIcon: View {
    let bars: Int
    var secured: Bool = true

    var body: some View {
        HStack(spacing: 4) {
            if secured {
                Image(systemName: "lock.fill")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Image(systemName: "wifi", variableValue: Double(bars) / 3.0)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - 앱 아이콘이 붙은 리스트 행 (알림/개인정보 보호 등에서 앱별 목록에 사용)

struct AppRow: View {
    let app: InstalledApp
    var trailing: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(app.color)
                .frame(width: 30, height: 30)
                .overlay(
                    Image(systemName: app.icon)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white)
                )
            Text(app.name)
            Spacer()
            if let trailing {
                Text(trailing)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
