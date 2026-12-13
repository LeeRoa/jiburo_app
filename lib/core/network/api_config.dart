/// 서버 주소. 실행할 때 바꿀 수 있다:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   (안드로이드 에뮬레이터)
///   flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080 (실제 기기, PC의 LAN IP)
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);

/// 카카오 네이티브 앱 키 (카카오 디벨로퍼스 > 앱 키 > 네이티브 앱 키).
/// 로그인과 지도에 함께 사용하며, Android/iOS 설정의 `kakao{키}` 스킴과 일치해야 한다.
const String kakaoNativeAppKey = String.fromEnvironment(
  'KAKAO_NATIVE_APP_KEY',
  defaultValue: '04be74ed68285278b91727fd307d390d',
);

/// 네이버 지도 Client ID (네이버 클라우드 플랫폼 > Maps > Application 인증 정보).
/// 앱의 패키지명(Android)과 번들 ID(iOS)가 같은 Application에 등록되어 있어야 한다.
const String naverMapClientId = String.fromEnvironment(
  'NAVER_MAPS_CLIENT_ID',
  defaultValue: 'al9ghtmjeb',
);
