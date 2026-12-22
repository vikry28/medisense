import '../../../core/logging/app_exception.dart';
import '../../../core/models/user.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/session_manager.dart';
import '../../../core/storage/cache_store.dart';
import '../../../core/utils/json_utils.dart';
import '../domain/auth_repository.dart';
import 'google_auth_service.dart';
import 'passkey_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._api,
    required this._session,
    required this._cache,
    required this._googleAuth,
    required this._passkeys,
  });

  static const String _userKey = 'auth.user';

  final ApiClient _api;
  final SessionManager _session;
  final CacheStore _cache;
  final GoogleAuthService _googleAuth;
  final PasskeyService _passkeys;

  @override
  Stream<void> get onSessionExpired => _session.onSessionExpired;

  @override
  Future<User?> restoreSession() async {
    final tokens = await _session.read();
    if (tokens == null) return null;

    final cached = await cachedUser();
    try {
      return await fetchProfile();
    } on AppException catch (error) {
      final offline = error.isNetwork || error.isTimeout;
      if (offline && cached != null) return cached;
      if (error.isSessionExpired) await _session.clear();
      rethrow;
    }
  }

  @override
  Future<RegisterOutcome> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _api.post(
      '/auth/register',
      body: <String, dynamic>{
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
    final data = asJsonMap(result.data);
    return RegisterOutcome(
      user: User.fromJson(asJsonMap(data['user'])),
      verificationRequired: asBool(
        data['verificationRequired'],
        fallback: true,
      ),
      resendAfterSeconds: asInt(data['resendAfterSeconds']) ?? 60,
    );
  }

  @override
  Future<User> verifyEmail({required String email, required String otp}) async {
    final result = await _api.post(
      '/auth/verify-email',
      body: <String, dynamic>{'email': email.trim(), 'otp': otp.trim()},
    );
    return _persistSession(result.data);
  }

  @override
  Future<ResendOutcome> resendVerification({required String email}) async {
    final result = await _api.post(
      '/auth/resend-verification',
      body: <String, dynamic>{'email': email.trim()},
    );
    final data = asJsonMap(result.data);
    return ResendOutcome(
      sent: asBool(data['sent'], fallback: true),
      resendAfterSeconds: asInt(data['resendAfterSeconds']) ?? 60,
    );
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final result = await _api.post(
      '/auth/login',
      body: <String, dynamic>{'email': email.trim(), 'password': password},
    );
    return _persistSession(result.data);
  }

  @override
  Future<User> signInWithGoogle() async {
    final String? idToken = await _googleAuth.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw const AppException(
        message: 'Google tidak mengembalikan ID token. Coba lagi.',
        code: 'AUTH_GOOGLE_FAILED',
      );
    }

    final result = await _api.post(
      '/auth/google',
      body: <String, dynamic>{'idToken': idToken},
    );
    return _persistSession(result.data);
  }

  @override
  Future<User> signInWithPasskey() async {
    final optionsResult = await _api.post('/auth/passkeys/login/options');
    final Map<String, dynamic> options = asJsonMap(
      asJsonMap(optionsResult.data)['options'],
    );
    final Map<String, dynamic> assertion = await _passkeys.authenticate(
      options,
    );

    final result = await _api.post(
      '/auth/passkeys/login/verify',
      body: <String, dynamic>{'response': assertion},
    );
    return _persistSession(result.data);
  }

  @override
  Future<bool> isPasskeyAvailable() => _passkeys.isAvailable();

  @override
  Future<bool> registerPasskey({String? name}) async {
    final optionsResult = await _api.post('/auth/passkeys/register/options');
    final Map<String, dynamic> options = asJsonMap(
      asJsonMap(optionsResult.data)['options'],
    );
    final Map<String, dynamic> attestation = await _passkeys.register(options);

    await _api.post(
      '/auth/passkeys/register/verify',
      body: <String, dynamic>{
        'response': attestation,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      },
    );
    return true;
  }

  @override
  Future<User> fetchProfile() async {
    final result = await _api.get('/users/me');
    final user = User.fromJson(asJsonMap(result.data));
    await _cacheUser(user);
    return user;
  }

  @override
  Future<void> logout() async {
    final tokens = await _session.read();
    if (tokens != null) {
      try {
        await _api.post(
          '/auth/logout',
          body: <String, dynamic>{'refreshToken': tokens.refreshToken},
        );
      } on AppException {
        // Best effort: the local session is cleared even when the call fails.
      }
    }
    await _clearLocal();
  }

  @override
  Future<void> logoutAll() async {
    try {
      await _api.post('/auth/logout-all');
    } on AppException {
      // Best effort, same as logout.
    }
    await _clearLocal();
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await _api.post(
      '/auth/forgot-password',
      body: <String, dynamic>{'email': email.trim()},
    );
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _api.post(
      '/auth/reset-password',
      body: <String, dynamic>{
        'email': email.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      },
    );
  }

  @override
  Future<User?> cachedUser() async {
    final cached = await _cache.read(_userKey);
    if (cached == null || cached.value is! Map) return null;
    try {
      return User.fromJson(asJsonMap(cached.value));
    } on Object {
      return null;
    }
  }

  Future<User> _persistSession(Object? payload) async {
    final data = asJsonMap(payload);
    final user = User.fromJson(asJsonMap(data['user']));
    final tokens = AuthTokens.fromJson(asJsonMap(data['tokens']));
    if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
      throw const AppException(
        message: 'The server did not return a token pair.',
        code: 'AUTH_UNAUTHORIZED',
        statusCode: 401,
        kind: AppErrorKind.api,
      );
    }
    await _session.save(tokens);
    await _cacheUser(user);
    return user;
  }

  Future<void> _cacheUser(User user) {
    return _cache.write(_userKey, user.toJson());
  }

  Future<void> _clearLocal() async {
    await _session.clear();
    // The snapshot cache belongs to the signed-in user. The theme preference
    // lives in a separate settings box and is left untouched.
    await _cache.clear();
  }
}
