import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';
import '../../../core/logging/app_exception.dart';

/// Thin wrapper around google_sign_in 7.x, which uses Android Credential
/// Manager and the native Google Sign-In SDK on iOS.
class GoogleAuthService {
  bool _initialized = false;

  Future<String?> getIdToken() async {
    if (!AppConfig.isGoogleConfigured) {
      throw const AppException(
        message: 'Login Google belum dikonfigurasi pada aplikasi ini.',
        code: 'AUTH_GOOGLE_NOT_CONFIGURED',
      );
    }

    final GoogleSignIn signIn = GoogleSignIn.instance;

    try {
      if (!_initialized) {
        await signIn.initialize(
          clientId: Platform.isIOS && AppConfig.googleIosClientId.isNotEmpty
              ? AppConfig.googleIosClientId
              : null,
          serverClientId: AppConfig.googleServerClientId,
        );
        _initialized = true;
      }

      if (!signIn.supportsAuthenticate()) {
        throw const AppException(
          message: 'Login Google belum tersedia di perangkat ini.',
          code: 'AUTH_GOOGLE_UNAVAILABLE',
        );
      }

      final GoogleSignInAccount account = await signIn.authenticate();
      final String? idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AppException(
          message: 'Google tidak mengembalikan ID token. Coba lagi.',
          code: 'AUTH_GOOGLE_FAILED',
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        throw const AppException(
          message: 'Login Google dibatalkan.',
          code: 'AUTH_GOOGLE_CANCELLED',
          kind: AppErrorKind.cancelled,
        );
      }
      throw const AppException(
        message:
            'Login Google gagal. Periksa konfigurasi OAuth dan coba lagi.',
        code: 'AUTH_GOOGLE_FAILED',
      );
    }
  }
}
