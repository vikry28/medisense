import 'dart:convert';
import 'dart:io';

import 'package:passkeys/authenticator.dart';
import 'package:passkeys/types.dart';

import '../../../core/config/app_config.dart';
import '../../../core/logging/app_exception.dart';

/// Wraps the platform passkey authenticator (Android Credential Manager and
/// iOS AuthenticationServices) and normalises its failures.
class PasskeyService {
  PasskeyService({PasskeyAuthenticator? authenticator})
    : _authenticator = authenticator ?? PasskeyAuthenticator();

  final PasskeyAuthenticator _authenticator;

  Future<bool> isAvailable() async {
    if (!AppConfig.passkeysEnabled) return false;
    try {
      if (Platform.isAndroid) {
        final availability = await _authenticator.getAvailability().android();
        return availability.hasPasskeySupport;
      }
      if (Platform.isIOS) {
        final availability = await _authenticator.getAvailability().iOS();
        return availability.hasPasskeySupport;
      }
      return false;
    } on Object {
      return false;
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> options) async {
    return _run(() async {
      final RegisterRequestType request = RegisterRequestType.fromJsonString(
        jsonEncode(options),
      );
      final RegisterResponseType response = await _authenticator.register(
        request,
      );
      return response.toJson();
    });
  }

  Future<Map<String, dynamic>> authenticate(Map<String, dynamic> options) async {
    return _run(() async {
      final AuthenticateRequestType request =
          AuthenticateRequestType.fromJsonString(jsonEncode(options));
      final AuthenticateResponseType response = await _authenticator.authenticate(
        request,
      );
      return response.toJson();
    });
  }

  Future<Map<String, dynamic>> _run(
    Future<Map<String, dynamic>> Function() operation,
  ) async {
    if (!AppConfig.passkeysEnabled) {
      throw const AppException(
        message: 'Login biometrik dinonaktifkan pada aplikasi ini.',
        code: 'AUTH_PASSKEY_NOT_CONFIGURED',
      );
    }

    try {
      return await operation();
    } on PasskeyAuthCancelledException {
      throw const AppException(
        message: 'Login biometrik dibatalkan.',
        code: 'AUTH_PASSKEY_CANCELLED',
        kind: AppErrorKind.cancelled,
      );
    } on NoCredentialsAvailableException {
      throw const AppException(
        message:
            'Belum ada biometrik tersimpan. Aktifkan biometrik dari menu Profil setelah masuk.',
        code: 'AUTH_PASSKEY_NO_CREDENTIAL',
      );
    } on ExcludeCredentialsCanNotBeRegisteredException {
      throw const AppException(
        message: 'Biometrik untuk akun ini sudah aktif di perangkat ini.',
        code: 'AUTH_PASSKEY_ALREADY_REGISTERED',
      );
    } on MissingGoogleSignInException {
      throw const AppException(
        message:
            'Masuk ke akun Google di perangkat ini terlebih dahulu untuk memakai biometrik.',
        code: 'AUTH_PASSKEY_UNAVAILABLE',
      );
    } on SyncAccountNotAvailableException {
      throw const AppException(
        message:
            'Akun sinkronisasi perangkat tidak tersedia. Coba lagi setelah masuk ke akun Google.',
        code: 'AUTH_PASSKEY_UNAVAILABLE',
      );
    } on DomainNotAssociatedException {
      throw const AppException(
        message:
            'Domain MediSense belum terhubung ke aplikasi ini. Hubungi administrator.',
        code: 'AUTH_PASSKEY_UNAVAILABLE',
      );
    } on DeviceNotSupportedException {
      throw const AppException(
        message: 'Perangkat ini belum mendukung login biometrik.',
        code: 'AUTH_PASSKEY_UNAVAILABLE',
      );
    } on PasskeyUnsupportedException {
      throw const AppException(
        message: 'Perangkat ini belum mendukung login biometrik.',
        code: 'AUTH_PASSKEY_UNAVAILABLE',
      );
    } on NoCreateOptionException {
      throw const AppException(
        message:
            'Tidak ada penyedia biometrik yang aktif. Aktifkan kunci layar terlebih dahulu.',
        code: 'AUTH_PASSKEY_UNAVAILABLE',
      );
    } on TimeoutException {
      throw const AppException(
        message: 'Login biometrik terlalu lama. Coba lagi.',
        code: 'AUTH_PASSKEY_TIMEOUT',
      );
    } on MalformedBase64Url {
      throw const AppException(
        message: 'Permintaan biometrik tidak valid. Coba lagi.',
        code: 'AUTH_PASSKEY_FAILED',
      );
    } on AuthenticatorException {
      throw const AppException(
        message: 'Login biometrik gagal. Coba lagi atau gunakan kata sandi.',
        code: 'AUTH_PASSKEY_FAILED',
      );
    }
  }
}
