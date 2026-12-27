import 'package:dio/dio.dart';
import 'package:familyshield/core/result/result.dart';

/// Shared Dio factory and PII-free error mapper.
/// Never logs request bodies, message text, phone numbers, or tokens.
abstract final class ApiClient {
  static Dio create({required String baseUrl, HttpClientAdapter? adapter}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        headers: const <String, Object>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
    }
    return dio;
  }

  static Failure mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode ?? 0;
        if (status == 401 || status == 403) return const UnauthorizedFailure();
        if (status == 429) return const RateLimitedFailure();
        if (status >= 400 && status < 500) return const ValidationFailure();
        if (status >= 500) return const ServerFailure();
        return const UnknownFailure();
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return const UnknownFailure();
    }
  }
}
