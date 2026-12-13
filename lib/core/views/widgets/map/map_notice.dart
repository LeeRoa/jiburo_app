import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jiburo_app/core/theme/app_colors.dart';
import 'package:jiburo_app/core/theme/app_fonts.dart';

/// 지도를 보여줄 수 없을 때 지도 자리에 표시하는 안내 화면
class MapNotice extends StatelessWidget {
  final String text;

  /// 원인 (디버그 빌드에서만 표시)
  final String? detail;

  /// 에뮬레이터(IS_EMULATOR=true)라서 지도를 끈 경우
  /// 카카오맵은 에뮬레이터(x86_64)용 네이티브 라이브러리가 없어 그리면 크래시함
  const MapNotice.emulator({super.key})
    : text = '에뮬레이터: 지도 비활성화',
      detail = null;

  /// 인증 실패 등으로 지도를 불러오지 못한 경우
  const MapNotice.failed(this.detail, {super.key}) : text = '지도를 불러오지 못했어요';

  @override
  Widget build(BuildContext context) {
    final cause = detail;
    return ColoredBox(
      color: AppColors.neutral95,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Text(
              text,
              style: AppFonts.b2nM.copyWith(color: AppColors.neutral60),
            ),
            if (kDebugMode && cause != null)
              Text(
                cause,
                textAlign: TextAlign.center,
                style: AppFonts.c1R.copyWith(color: AppColors.neutral60),
              ),
          ],
        ),
      ),
    );
  }
}
