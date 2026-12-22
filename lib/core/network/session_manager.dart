import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../logging/app_exception.dart';
import '../logging/error_mapper.dart';
import '../logging/app_logger.dart';
import '../models/user.dart';
import '../utils/json_utils.dart';
import 'session_events.dart';
import 'token_store.dart';

class SessionManager {
  SessionManager({
    required this._store,
    required this._refreshDio,
    required this._events,
  });

  static const Duration _leeway = Duration(
    seconds: AppConfig.accessTokenRefreshLeewaySeconds,
  );

  final TokenStore _store;
  final Dio _refreshDio;
  final SessionEvents _events;

  Future<AuthTokens>? _inFlight;

  Stream<void> get onSessionExpired => _events.onSessionExpired;

  Future<AuthTokens?> read() => _store.read();

  Future<AuthTokens> accessToken({bool forceRefresh = false}) async {
    final tokens = await _store.read();
    if (tokens == null) {
      throw const AppException(
        message: 'Not signed in.',
        code: 'AUTH_UNAUTHORIZED',
        statusCode: 401,
        kind: AppErrorKind.api,
      );
    }
    if (!forceRefresh && !tokens.expiresWithin(_leeway)) return tokens;
    return refresh();
  }

  Future<AuthTokens> refresh() {
    final existing = _inFlight;
    if (existing != null) return existing;

    final future = _performRefresh().whenComplete(() {
      _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  Future<AuthTokens> _performRefresh() async {
    final current = await _store.read();
    if (current == null || current.refreshToken.isEmpty) {
      throw const AppException(
        message: 'No refresh token is stored.',
        code: 'AUTH_REFRESH_INVALID',
        statusCode: 401,
        kind: AppErrorKind.api,
      );
    }

    AppLogger.debug('Refreshing access token');
    try {
      final response = await _refreshDio.post<dynamic>(
        '/auth/refresh',
        data: <String, dynamic>{'refreshToken': current.refreshToken},
      );
      final body = asJsonMap(response.data);
      final tokens = AuthTokens.fromJson(asJsonMap(body['data']));
      if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
        throw const AppException(
          message: 'The refresh response did not contain a token pair.',
          code: 'AUTH_REFRESH_INVALID',
          statusCode: 401,
          kind: AppErrorKind.api,
        );
      }
      await _store.write(tokens);
      AppLogger.debug('Access token refreshed');
      return tokens;
    } on DioException catch (error) {
      final mapped = mapDioException(error);
      AppLogger.warning(
        'Token refresh failed',
        error: mapped.message,
        context: <String, Object?>{'code': mapped.code},
      );
      if (mapped.statusCode == 401) {
        await expire();
      }
      throw mapped;
    }
  }

  Future<void> save(AuthTokens tokens) => _store.write(tokens);

  Future<void> clear() => _store.clear();

  Future<void> expire() async {
    await _store.clear();
    AppLogger.info('Session expired; tokens cleared');
    _events.sessionExpired();
  }
}
