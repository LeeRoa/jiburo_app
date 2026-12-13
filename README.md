# jiburo

실종 동물을 등록하고, 주변 게시글을 지도에서 찾아 제보자와 채팅할 수 있는 Flutter 앱입니다. Android와 iOS를 대상으로 합니다.

## 주요 기능

- **홈:** 카카오맵에서 내 주변 실종 게시글 확인
- **실종 등록:** 위치, 내용, 사진, 메모를 단계별로 입력
- **메세지:** 게시글 기반 실시간 채팅 (텍스트, 사진)
- **저장:** 저장한 게시글 목록
- **마이페이지:** 프로필 수정, 내 게시물, 내 활동
- **로그인:** 카카오, 네이버, 구글

## 시작하기

### 준비물

- Flutter SDK (Dart 3.10.8 이상 포함)
- Android Studio와 Android SDK
- iOS 빌드 시 Mac과 Xcode
- `8080` 포트에서 실행 중인 jiburo 백엔드 서버

### 1. 패키지 설치

```bash
flutter pub get
```

### 2. 환경 값 설정

`.env.example`을 복사해 `.env`를 만들고 값을 채웁니다. `.env`는 Git에 올라가지 않습니다.

```bash
cp .env.example .env
```

### 3. 실행

```bash
flutter run --dart-define-from-file=.env
```

Android Studio에서는 **Run → Edit Configurations → Additional run args**에 `--dart-define-from-file=.env`를 한 번 등록하면 실행 버튼으로 바로 실행할 수 있습니다.

`.env` 값은 빌드할 때 들어갑니다. 값을 바꾼 뒤에는 핫 리로드 대신 앱을 다시 실행하세요.

#### Android 실제 기기로 실행

폰의 개발자 옵션에서 USB 디버깅을 켜고 연결한 뒤, 폰의 `localhost:8080`을 PC 서버로 이어줍니다. 케이블을 다시 연결할 때마다 실행해야 합니다.

```bash
adb reverse tcp:8080 tcp:8080
```

기기가 여러 대면 `flutter devices`로 기기 ID를 확인해 `adb -s <기기ID>`, `flutter run -d <기기ID>`로 지정합니다.

## 카카오 설정

카카오 로그인과 카카오맵을 쓰려면 [카카오 디벨로퍼스](https://developers.kakao.com)의 해당 앱에 아래 정보를 등록해야 합니다.

- Android 패키지명: `com.ondo.jiburo.jiburo_app`
- 디버그 키 해시: 개발 PC마다 다르므로 각자 추가

디버그 키 해시는 아래 명령으로 확인합니다. Windows에서는 Git Bash에서 실행하세요.

```bash
keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android | openssl sha1 -binary | openssl base64
```

앱 키를 바꿀 때는 `.env`와 함께 아래 파일의 `kakao{앱 키}` 값도 수정해야 로그인 후 앱으로 돌아올 수 있습니다.

- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`

## 프로젝트 구조

```
lib/
├── main.dart       # 앱 시작점
├── core/           # 공통 코드 (네트워크, 라우터, 테마, 공용 위젯 등)
├── features/       # 기능별 코드
│   ├── auth/         # 로그인
│   ├── chat/         # 채팅
│   ├── common_code/  # 공통 코드 조회
│   ├── home/         # 홈 지도
│   ├── lost_post/    # 실종 게시글 등록, 목록, 상세
│   ├── notification/ # 알림
│   ├── save/         # 저장 목록
│   └── user/         # 마이페이지
└── models/         # 공용 모델
```

기능 폴더는 필요에 따라 `data`(API 호출), `domain`(인터페이스), `dto`(요청·응답 모델), `providers`(상태), `views`(화면)로 나뉩니다.

| 용도 | 패키지 |
|---|---|
| 상태 관리 | `flutter_riverpod` |
| 라우팅 | `go_router` |
| HTTP 통신 | `dio` |
| 실시간 채팅 | `stomp_dart_client` |
| 지도 | `kakao_map_sdk` |
| 토큰 저장 | `flutter_secure_storage` |

## 개발

```bash
# 정적 분석
flutter analyze

# DTO 수정 후 *.g.dart 다시 생성
dart run build_runner build
```
