import 'package:flutter/material.dart';
import 'package:jiburo_app/core/config/dev_flags.dart';
import 'package:jiburo_app/core/config/map_config.dart';
import 'package:jiburo_app/core/views/widgets/map/kakao_map_screen.dart';
import 'package:jiburo_app/core/views/widgets/map/naver_map_screen.dart';
import 'package:jiburo_app/core/views/widgets/map/map_frame.dart';
import 'package:jiburo_app/core/views/widgets/map/map_notice.dart';
import 'package:jiburo_app/features/lost_post/dto/post_summary.dart';

/// 환경 값 MAP_PROVIDER에 따라 네이버 지도 또는 카카오맵을 표시하는 공용 지도 화면
class MapScreen extends StatelessWidget {
  /// 지도를 움직이기 시작했을 때
  final VoidCallback onTap;

  /// 지도 움직임이 끝났을 때
  final VoidCallback onTapReset;
  final double floatingBottom;
  final bool hasPin;

  /// 지도에 표시할 게시글 마커
  final List<PostSummary> pins;

  /// 마커를 눌렀을 때 (게시글 ID)
  final void Function(String postId)? onPinTap;

  /// 지도 화면 영역이 바뀌었을 때 (이동·확대 후) 마커를 다시 불러오기 위한 알림
  final void Function(
    double minLat,
    double maxLat,
    double minLng,
    double maxLng,
  )?
  onViewportChanged;

  const MapScreen({
    super.key,
    required this.onTap,
    required this.onTapReset,
    this.floatingBottom = 75,
    this.hasPin = false,
    this.pins = const [],
    this.onPinTap,
    this.onViewportChanged,
  });

  @override
  Widget build(BuildContext context) {
    // 에뮬레이터에서는 지도 종류와 관계없이 대체 화면 표시 (IS_EMULATOR=true)
    if (isEmulator) {
      return MapFrame(
        map: const MapNotice.emulator(),
        isLoading: false,
        hasPin: hasPin,
        floatingBottom: floatingBottom,
        onMyLocation: () {},
      );
    }
    return switch (mapProvider) {
      MapProvider.naver => NaverMapScreen(
        onTap: onTap,
        onTapReset: onTapReset,
        floatingBottom: floatingBottom,
        hasPin: hasPin,
        pins: pins,
        onPinTap: onPinTap,
        onViewportChanged: onViewportChanged,
      ),
      MapProvider.kakao => KakaoMapScreen(
        onTap: onTap,
        onTapReset: onTapReset,
        floatingBottom: floatingBottom,
        hasPin: hasPin,
        pins: pins,
        onPinTap: onPinTap,
        onViewportChanged: onViewportChanged,
      ),
    };
  }
}
