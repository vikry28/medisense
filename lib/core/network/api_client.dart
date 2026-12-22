import 'package:dio/dio.dart';

import '../logging/app_exception.dart';
import '../logging/error_mapper.dart';
import '../utils/json_utils.dart';

class ApiMeta {
  const ApiMeta({
    required this.limit,
    required this.hasMore,
    this.nextCursor,
    this.total,
  });

  final int limit;
  final bool hasMore;
  final String? nextCursor;
  final int? total;

  factory ApiMeta.fromJson(Map<String, dynamic> json) {
    return ApiMeta(
      limit: asInt(json['limit']) ?? 0,
      hasMore: asBool(json['hasMore']),
      nextCursor: asString(json['nextCursor']),
      total: asInt(json['total']),
    );
  }
}

class ApiResult {
  const ApiResult({this.data, this.meta, required this.statusCode});

  final dynamic data;
  final ApiMeta? meta;
  final int statusCode;

  factory ApiResult.fromResponse(Response<dynamic> response) {
    final body = response.data;
    if (body is Map) {
      final map = asJsonMap(body);
      return ApiResult(
        data: map['data'],
        meta: map['meta'] is Map
            ? ApiMeta.fromJson(asJsonMap(map['meta']))
            : null,
        statusCode: response.statusCode ?? 200,
      );
    }
    return ApiResult(data: body, statusCode: response.statusCode ?? 200);
  }
}

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<ApiResult> get(String path, {Map<String, dynamic>? query}) {
    return _send('GET', path, query: query);
  }

  Future<ApiResult> post(String path, {Object? body}) {
    return _send('POST', path, body: body);
  }

  Future<ApiResult> patch(String path, {Object? body}) {
    return _send('PATCH', path, body: body);
  }

  Future<ApiResult> put(String path, {Object? body}) {
    return _send('PUT', path, body: body);
  }

  Future<ApiResult> delete(String path, {Object? body}) {
    return _send('DELETE', path, body: body);
  }

  Future<ApiResult> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: _withoutNulls(query),
        options: Options(method: method),
      );
      return ApiResult.fromResponse(response);
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } on Object catch (error) {
      throw AppException(message: error.toString());
    }
  }

  static Map<String, dynamic>? _withoutNulls(Map<String, dynamic>? query) {
    if (query == null) return null;
    final cleaned = <String, dynamic>{};
    for (final entry in query.entries) {
      if (entry.value != null) cleaned[entry.key] = entry.value;
    }
    return cleaned.isEmpty ? null : cleaned;
  }
}
