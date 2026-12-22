import 'package:dio/dio.dart';

import '../logging/app_logger.dart';

class LoggingInterceptor extends Interceptor {
  static const String _stopwatchKey = 'logging.stopwatch';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_stopwatchKey] = Stopwatch()..start();
    AppLogger.debug(
      'HTTP ${options.method} ${options.uri.path}',
      context: <String, Object?>{'baseUrl': options.baseUrl},
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final Stopwatch? stopwatch =
        response.requestOptions.extra[_stopwatchKey] as Stopwatch?;
    AppLogger.debug(
      'HTTP ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri.path}',
      context: <String, Object?>{'ms': stopwatch?.elapsedMilliseconds ?? 0},
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final Stopwatch? stopwatch =
        err.requestOptions.extra[_stopwatchKey] as Stopwatch?;
    AppLogger.warning(
      'HTTP ${err.requestOptions.method} ${err.requestOptions.uri.path} failed',
      error: err.error ?? err.message,
      stackTrace: err.stackTrace,
      context: <String, Object?>{
        'type': err.type.name,
        'status': err.response?.statusCode,
        'ms': stopwatch?.elapsedMilliseconds ?? 0,
        if (_serverDetail(err) case final String detail) 'detail': detail,
      },
    );
    handler.next(err);
  }

  /// Extracts the `detail`/`message` from an RFC 9457 problem response so the
  /// failing endpoint reports an actionable reason instead of a generic 500.
  String? _serverDetail(DioException err) {
    final Object? body = err.response?.data;
    if (body is Map) {
      final Object? detail = body['detail'] ?? body['message'];
      if (detail is String && detail.isNotEmpty) return detail;
      if (detail is List) return detail.join('; ');
    }
    return null;
  }
}
