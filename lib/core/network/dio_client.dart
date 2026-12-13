import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jiburo_app/core/network/api_config.dart';
import 'package:jiburo_app/core/network/reissue_interceptor.dart';
import 'package:jiburo_app/core/utils/error_logger.dart';
import 'auth_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  dio.interceptors.add(AuthInterceptor());

  dio.interceptors.add(ReissueInterceptor(dio: dio, ref: ref));

  // 토큰 재발급으로 복구된 요청은 남기지 않도록 마지막에 등록
  dio.interceptors.add(ErrorLogInterceptor());

  return dio;
});
