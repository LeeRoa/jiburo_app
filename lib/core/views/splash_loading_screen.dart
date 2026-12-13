import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:jiburo_app/core/routes/app_paths.dart';
import 'package:jiburo_app/features/auth/providers/auth_provider.dart';
import 'package:jiburo_app/features/common_code/providers/common_code_provider.dart';
import 'package:jiburo_app/features/lost_post/providers/location_state.dart';
import 'package:jiburo_app/core/theme/app_colors.dart';
import 'package:kakao_map_sdk/kakao_map_sdk.dart';
import 'package:jiburo_app/core/config/dev_flags.dart';
import 'package:jiburo_app/core/config/map_config.dart';
import 'package:jiburo_app/core/network/api_config.dart';

class SplashLoadingScreen extends ConsumerStatefulWidget {
  const SplashLoadingScreen({super.key});

  @override
  ConsumerState<SplashLoadingScreen> createState() =>
      _SplashLoadingScreenState();
}

class _SplashLoadingScreenState extends ConsumerState<SplashLoadingScreen> {
  Future<void> _initNavigate() async {
    ref.read(commonCodeProvider);

    await Future.wait([
      // 자동 로그인 (스플래시 대기 시간과 병렬 처리)
      ref.read(authProvider.notifier).restoreSession(),
      _initMap(),
      _getCurrentLocation(),
      Future.delayed(Duration(seconds: 3)),
    ]);

    if (!mounted) return;

    context.go(AppPaths.home);
  }

  /// 환경 값 MAP_PROVIDER로 선택한 지도 SDK만 초기화
  Future<void> _initMap() async {
    if (isEmulator) return; // 에뮬레이터에서는 지도를 쓰지 않으므로 초기화 건너뜀
    switch (mapProvider) {
      case MapProvider.naver:
        await FlutterNaverMap().init(
          clientId: naverMapClientId,
          onAuthFailed: (e) {
            debugPrint('[네이버 지도 인증 실패] $e');
            naverMapError.value = '네이버 지도 인증 실패 (${e.code})';
          },
        );
      case MapProvider.kakao:
        await KakaoMapSdk.instance.initialize(kakaoNativeAppKey);
    }
  }

  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    // 권한 확인 후 위치 요청
    Position position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.medium),
    );

    LocationState.lat = position.latitude;
    LocationState.lng = position.longitude;
  }

  @override
  void initState() {
    super.initState();
    _initNavigate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.point50,
      body: Padding(
        padding: const EdgeInsets.only(top: 150, bottom: 45),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset('assets/images/pet-img.png'),
                      SvgPicture.asset('assets/images/pet-icons.svg'),
                    ],
                  ),
                  SizedBox(height: 27),
                  SvgPicture.asset('assets/images/text.svg'),
                ],
              ),
              SizedBox(height: 181),
              SvgPicture.asset(
                'assets/images/logos/Jiburo-text-logo-white.svg',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
