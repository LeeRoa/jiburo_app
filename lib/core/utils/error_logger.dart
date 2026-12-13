import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 화면에서 처리하고 넘어가는 에러를 콘솔에 남김 (디버그 빌드에서만 출력)
/// 서버 요청 에러는 ErrorLogInterceptor가 이미 남기므로 중복 출력하지 않음
void logError(Object error, [StackTrace? stack]) {
  if (!kDebugMode || error is DioException) return;
  debugPrint('[에러] ${error.runtimeType}: $error');
  if (stack != null) debugPrint('$stack');
}

/// 서버 요청 실패 로그 (토큰 노출 방지를 위해 헤더, 쿼리, 요청 본문은 제외)
class ErrorLogInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final uri = err.requestOptions.uri;
      debugPrint(
        '[API 에러] ${err.requestOptions.method} ${uri.origin}${uri.path}\n'
        '  상태: ${err.response?.statusCode ?? '응답 없음'} (${err.type.name})\n'
        '  내용: ${err.response?.data ?? err.error ?? err.message}',
      );
    }
    handler.next(err);
  }
}

/// Riverpod provider에서 발생한 에러 로그
class ErrorLogObserver extends ProviderObserver {
  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) => logError(error, stackTrace);
}
