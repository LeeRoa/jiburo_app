// 에뮬레이터 여부
// 애뮬레이터 환경에서 정상적으로 동작할 수 있도록 처리(카카오맵 네이티브 라이브러리 건너뛰기, 로컬 서버 연결 주소)
// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080 --dart-define=IS_EMULATOR=true  (안드로이드 에뮬레이터)
const bool isEmulator = bool.fromEnvironment('IS_EMULATOR');