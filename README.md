# ipad_setting

아이패드(iPadOS 18)의 설정 앱을 최대한 똑같이 재현한 SwiftUI 프로젝트입니다. `img/` 폴더의 실제 기기 스크린샷(iPad Air 11-inch M3, iPadOS 18.3.2)을 기준으로 화면을 맞췄습니다.

- 위치: `iPadSettingsClone.swiftpm`
- 형식: Swift Playgrounds "App" 프로젝트(.swiftpm) — Xcode와 iPad의 Swift Playgrounds 앱 양쪽에서 바로 열어 실행할 수 있습니다.
- 홈 화면에는 직접 그린 톱니바퀴 아이콘과 함께 "설정"이라는 이름으로 표시됩니다.

## 실행 방법

### iPad (Swift Playgrounds 앱)
1. App Store에서 **Swift Playgrounds** 앱 설치
2. 이 저장소를 iCloud Drive/파일 앱 등으로 iPad에 옮긴 뒤 `iPadSettingsClone.swiftpm` 폴더를 Swift Playgrounds에서 열기
3. 우측 상단 실행(▶) 버튼으로 바로 실행

### Mac (Xcode)
1. Xcode에서 `File > Open...` 으로 `iPadSettingsClone.swiftpm` 폴더 선택
2. 시뮬레이터를 iPad로 선택 후 실행(⌘R)

## 구현 범위

- iPadOS 18과 동일한 사이드바 구성: 프로필 배너("iPad 백업 안 됨 ①" 포함) → 에어플레인 모드/Wi-Fi/Bluetooth/배터리 → 일반~Apple Pencil → 알림~화면 사용 시간 → Face ID/개인정보 보호 → App Store/지갑/Game Center → 하단 "앱" 단일 행
- 선택 기반 `NavigationSplitView`: 사이드바 선택 유지 + 상세 화면 교체, 실행 시 "일반"이 기본 선택
- **실제 기기 값 사용**: iPadOS 버전, 모델명(하드웨어 식별자 매핑), 저장 공간(전체/사용 가능), 배터리 잔량·충전 상태, 화면 밝기
- 일반: 스크린샷과 동일한 헤더 카드 + 아이콘 행 (AppleCare 및 보증, AirDrop, 사전, 서체, 자동 완성 및 암호, TV 제공업체 등)
- 일반 > 정보: 모델 번호 탭 시 판매 번호(MCG24KH/A) ↔ 모델 코드(A3267) 전환 등 실제 동작 재현
- Apple 계정 페이지: 이니셜 아바타, iCloud 200GB, 기기 5대 목록 등 스크린샷과 동일
- 디스플레이 및 밝기: 라이트/다크 미리보기 카드로 **실제 다크 모드 전환**, 밝기 슬라이더로 **실제 화면 밝기 조절**
- Wi-Fi: 검색 스피너가 돌지만 아무 네트워크도 발견되지 않는 상태(의도된 구성), Bluetooth: 커스텀 룬(ᛒ) 아이콘 + 기기 연결/해제 데모
- 알림/사운드/집중 모드/화면 사용 시간, 손쉬운 사용, 개인정보 보호(권한 카테고리별 앱 허용), Face ID, App Store, 지갑, Game Center, 앱별 상세 설정 화면

토글/슬라이더 값은 실행 중 실제로 반응하지만 대부분 데모용 데이터입니다. 일련 번호·Wi-Fi 주소 등 시스템이 앱에 공개하지 않는 값은 실제 기기에서 옮겨 적은 상수입니다(`Sources/AppModule/DeviceInfo.swift`에서 수정 가능).

## 참고

- `img/` — 화면을 맞추는 기준이 된 실제 설정 앱 스크린샷 3장
- `tools/make_icon.py` — 앱 아이콘(톱니바퀴 PNG) 생성 스크립트 (`python3 tools/make_icon.py 출력.png`, Pillow 필요)
