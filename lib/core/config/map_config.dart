import 'package:flutter/foundation.dart';

/// 사용할 지도 종류 (환경 값 MAP_PROVIDER: naver 또는 kakao, 기본값 naver)
enum MapProvider { naver, kakao }

const MapProvider mapProvider =
    String.fromEnvironment('MAP_PROVIDER') == 'kakao'
    ? MapProvider.kakao
    : MapProvider.naver;

/// 네이버 지도 인증 실패 원인 (정상이면 null)
/// 네이버는 지도 위젯이 아니라 SDK 초기화 때 등록한 함수로 실패를 알려주므로 여기에 보관
final ValueNotifier<String?> naverMapError = ValueNotifier(null);
