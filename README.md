# Caffeinate

`caffeinate -disu`를 실행하는 macOS 메뉴바 앱입니다. 앱을 열면 즉시 잠자기 방지를 켜고, 메뉴바의 ☕ ON/OFF에서 켜기·끄기·종료를 선택합니다. 앱 종료 시 잠자기 방지도 해제합니다.

## 실행

Finder에서 `실행.command`를 더블클릭합니다. 앱이 없으면 먼저 빌드합니다. 빌드 후에는 `dist/Caffeinate.app`을 직접 열거나 Dock에 추가할 수 있습니다.

## 개발 및 빌드

macOS와 Xcode Command Line Tools가 필요합니다. 별도 패키지 의존성은 없습니다.

```sh
./scripts/build.sh
open dist/Caffeinate.app
```

소스를 수정한 뒤에는 앱을 종료하고 다시 빌드하세요. `빌드.command`를 더블클릭해도 됩니다. 빌드는 현재 Mac 아키텍처를 대상으로 하며 로컬 실행용 임시 서명을 적용합니다. 다른 Mac용 배포 및 공증은 포함하지 않습니다.

## 구성

- `Sources/main.swift`: 메뉴바 및 caffeinate 프로세스 관리
- `Resources/Info.plist`: 앱 번들 설정
- `scripts/build.sh`: 컴파일, 앱 번들 생성, 서명 검증
- `실행.command` / `빌드.command`: Finder 실행 진입점
- `dist/`: 생성되는 앱
- `.build/`: 재생성 가능한 컴파일 캐시
- `docs/사용법.txt`: 간단한 사용 안내

## 동작 확인

```sh
pgrep -fl caffeinate
pmset -g assertions
```

`caffeinate -disu -w <앱 PID>`와 해당 프로세스의 잠자기 방지 항목을 확인하세요. 메뉴바에서 끄면 해당 caffeinate 프로세스가 종료되어야 합니다. 다른 앱이 보유한 assertion은 남을 수 있습니다. `-s`는 전원 연결 시 적용되며, 덮개를 닫았을 때 잠자기를 막는 용도는 아닙니다.
