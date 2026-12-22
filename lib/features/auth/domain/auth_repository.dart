import '../../../core/models/user.dart';

class RegisterOutcome {
  const RegisterOutcome({
    required this.user,
    required this.verificationRequired,
    required this.resendAfterSeconds,
  });

  final User user;
  final bool verificationRequired;
  final int resendAfterSeconds;
}

class ResendOutcome {
  const ResendOutcome({required this.sent, required this.resendAfterSeconds});

  final bool sent;
  final int resendAfterSeconds;
}

abstract class AuthRepository {
  Future<User?> restoreSession();

  Future<RegisterOutcome> register({
    required String name,
    required String email,
    required String password,
  });

  Future<User> verifyEmail({required String email, required String otp});

  Future<ResendOutcome> resendVerification({required String email});

  Future<User> login({required String email, required String password});

  Future<User> signInWithGoogle();

  Future<User> signInWithPasskey();

  Future<bool> isPasskeyAvailable();

  Future<bool> registerPasskey({String? name});

  Future<User> fetchProfile();

  Future<void> logout();

  Future<void> logoutAll();

  Future<void> requestPasswordReset({required String email});

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<User?> cachedUser();

  Stream<void> get onSessionExpired;
}
