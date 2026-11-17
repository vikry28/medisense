import 'package:dio/dio.dart';

import '../error/app_exception.dart';
import '../error/problem_details.dart';
import '../utils/json_utils.dart';

AppException mapDioException(DioException error) {
  final wrapped = error.error;
  if (wrapped is AppException) return wrapped;

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return AppException.timeout();
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return AppException.network();
    case DioExceptionType.cancel:
      return const AppException(
        message: 'Request cancelled.',
        code: 'CANCELLED',
        kind: AppErrorKind.cancelled,
      );
    case DioExceptionType.badResponse:
      return _fromResponse(error);
    case DioExceptionType.transformTimeout:
      throw UnimplementedError();
  }
}

AppException _fromResponse(DioException error) {
  final response = error.response;
  final status = response?.statusCode;
  final body = response?.data;

  if (body is Map) {
    return ProblemDetails.fromJson(asJsonMap(body)).toException();
  }

  if (body is String && body.isNotEmpty) {
    return AppException(
      message: body,
      code: status == 401 ? 'AUTH_UNAUTHORIZED' : 'HTTP_$status',
      statusCode: status,
      kind: AppErrorKind.api,
    );
  }

  return AppException(
    message: status == null ? 'Request failed.' : 'Request failed ($status).',
    code: status == 401 ? 'AUTH_UNAUTHORIZED' : 'HTTP_$status',
    statusCode: status,
    kind: AppErrorKind.api,
  );
}
