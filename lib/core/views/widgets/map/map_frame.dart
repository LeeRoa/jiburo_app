import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jiburo_app/core/theme/app_colors.dart';
import 'package:jiburo_app/core/theme/app_fonts.dart';
import 'package:jiburo_app/core/views/widgets/map/map_notice.dart';
import 'package:jiburo_app/features/lost_post/providers/add_post_provider.dart';

/// 지도 종류와 관계없이 공통으로 쓰는 지도 바깥 UI (위치 말풍선, 로딩 이미지, 내 위치 버튼)
class MapFrame extends ConsumerWidget {
  final Widget map;

  /// 로딩 이미지 표시 여부
  final bool isLoading;

  /// 지도를 불러오지 못한 원인 (있으면 지도 대신 실패 안내 표시)
  final String? error;
  final bool hasPin;
  final double floatingBottom;
  final VoidCallback onMyLocation;

  const MapFrame({
    super.key,
    required this.map,
    required this.isLoading,
    this.error,
    required this.hasPin,
    required this.floatingBottom,
    required this.onMyLocation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addPost = ref.watch(addPostProvider);

    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(child: map),

          if (error != null)
            Positioned.fill(child: MapNotice.failed(error))
          else if (isLoading)
            Positioned.fill(
              child: Image.asset(
                'assets/images/map_skeleton.png',
                fit: BoxFit.cover,
              ),
            ),

          if (hasPin && error == null && !isLoading)
            Positioned(
              top: 280,
              left: 0,
              right: 0,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.point50,
                      ),
                      child: Text(
                        addPost.locationName ?? '서울시청',
                        style: AppFonts.l1nM.copyWith(color: AppColors.white),
                      ),
                    ),
                    SvgPicture.asset('assets/images/balloon_tail.svg'),
                  ],
                ),
              ),
            ),
        ],
      ),

      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: floatingBottom),
        child: SizedBox(
          width: 40,
          height: 40,
          child: FloatingActionButton(
            onPressed: onMyLocation,
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(80),
            ),
            child: Icon(Icons.my_location, color: AppColors.blue, size: 20),
          ),
        ),
      ),
    );
  }
}
