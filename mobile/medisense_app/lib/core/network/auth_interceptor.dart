import 'package:dio/dio.dart';

import '../logging/app_exception.dart';
import '../logging/app_logger.dart';
import 'session_manager.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this._session, required this._dio});

  static const String _retriedKey = 'auth.retried';
  static const List<String> _anonymousPaths = <String>[
    '/auth/login',
    '/auth/register',
    '/auth/verify-email',
    '/auth/resend-verification',
    '/auth/refresh',
  ];

  final SessionManager _session;
  final Dio _dio;

  static bool _isAnonymous(String path) {
    return _anonymousPaths.any(path.contains);
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isAnonymous(options.path)) {
      handler.next(options);
      return;
    }

    try {
      final tokens = await _session.accessToken();
      options.headers['Authorization'] =
          '${tokens.tokenType} ${tokens.accessToken}';
      handler.next(options);
    } on Object catch (error) {
      final exception = error is AppException
          ? error
          : AppException(message: error.toString());
      handler.reject(
        DioException(requestOptions: options, error: exception),
        true,
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final alreadyRetried = options.extra[_retriedKey] == true;

    if (err.response?.statusCode != 401 ||
        _isAnonymous(options.path) ||
        alreadyRetried) {
      handler.next(err);
      return;
    }

    try {
      AppLogger.debug(
        'Retrying ${options.method} ${options.path} after refresh',
      );
      final tokens = await _session.refresh();
      final retry = options.copyWith(
        headers: <String, dynamic>{
          ...options.headers,
          'Authorization': '${tokens.tokenType} ${tokens.accessToken}',
        },
        extra: <String, dynamic>{...options.extra, _retriedKey: true},
      );
      final response = await _dio.fetch<dynamic>(retry);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } on Object catch (refreshError) {
      final exception = refreshError is AppException
          ? refreshError
          : AppException(message: refreshError.toString());
      handler.reject(
        DioException(
          requestOptions: options,
          response: err.response,
          type: DioExceptionType.badResponse,
          error: exception,
        ),
        true,
      );
    }
  }
}
