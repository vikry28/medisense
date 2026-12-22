import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/app_exception.dart';
import '../../../../core/models/user.dart';
import '../../domain/auth_repository.dart';

enum LoginMethod { password, google, passkey }

class LoginState extends Equatable {
  const LoginState({
    this.submitting = false,
    this.method,
    this.error,
    this.needsVerificationEmail,
    this.resendAfterSeconds = 60,
    this.user,
  });

  final bool submitting;
  final LoginMethod? method;
  final String? error;
  final String? needsVerificationEmail;
  final int resendAfterSeconds;
  final User? user;

  bool get needsVerification => needsVerificationEmail != null;

  @override
  List<Object?> get props => <Object?>[
    submitting,
    method,
    error,
    needsVerificationEmail,
    resendAfterSeconds,
    user?.id,
  ];
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(const LoginState());

  final AuthRepository _repository;

  Future<void> submit({required String email, required String password}) {
    return _run(
      LoginMethod.password,
      () => _repository.login(email: email, password: password),
      email: email,
    );
  }

  Future<void> submitGoogle() {
    return _run(LoginMethod.google, _repository.signInWithGoogle);
  }

  Future<void> submitPasskey() {
    return _run(LoginMethod.passkey, _repository.signInWithPasskey);
  }

  Future<void> _run(
    LoginMethod method,
    Future<User> Function() action, {
    String? email,
  }) async {
    if (isClosed || state.submitting) return;
    emit(LoginState(submitting: true, method: method));

    try {
      final User user = await action();
      if (isClosed) return;
      emit(LoginState(user: user, method: method));
    } on AppException catch (error) {
      if (isClosed) return;
      if (method == LoginMethod.password && error.isEmailNotVerified) {
        emit(
          LoginState(
            method: method,
            error: error.userMessage,
            needsVerificationEmail: error.email ?? email?.trim(),
            resendAfterSeconds: error.resendAfterSeconds ?? 60,
          ),
        );
        return;
      }

      final String? message = _messageFor(error, method);
      emit(LoginState(method: method, error: message));
    } on Object {
      if (isClosed) return;
      emit(LoginState(method: method, error: _fallbackFor(method)));
    }
  }

  String _fallbackFor(LoginMethod method) {
    switch (method) {
      case LoginMethod.password:
        return 'Login gagal. Coba lagi.';
      case LoginMethod.google:
        return 'Login Google gagal. Coba lagi.';
      case LoginMethod.passkey:
        return 'Login biometrik gagal. Coba lagi.';
    }
  }

  String? _messageFor(AppException error, LoginMethod method) {
    if (method == LoginMethod.password) {
      return error.userMessage;
    }

    switch (error.code) {
      case 'AUTH_GOOGLE_CANCELLED':
      case 'AUTH_PASSKEY_CANCELLED':
        return null;
      case 'AUTH_GOOGLE_NOT_CONFIGURED':
        return 'Login Google belum dikonfigurasi pada aplikasi ini.';
      case 'AUTH_GOOGLE_TOKEN_INVALID':
        return 'Verifikasi Google gagal. Silakan coba lagi.';
      case 'AUTH_GOOGLE_FAILED':
        return error.message.isNotEmpty
            ? error.message
            : 'Login Google gagal. Coba lagi.';
      case 'AUTH_PASSKEY_NOT_CONFIGURED':
        return 'Login biometrik belum dikonfigurasi di server.';
      case 'AUTH_PASSKEY_FAILED':
      case 'AUTH_PASSKEY_TIMEOUT':
      case 'AUTH_PASSKEY_UNAVAILABLE':
      case 'AUTH_PASSKEY_NO_CREDENTIAL':
      case 'AUTH_PASSKEY_ALREADY_REGISTERED':
        return error.message.isNotEmpty
            ? error.message
            : 'Login biometrik gagal. Coba lagi.';
      default:
        return error.message.isNotEmpty ? error.message : error.userMessage;
    }
  }

  void clearError() {
    if (isClosed || state.error == null) return;
    emit(
      LoginState(
        method: state.method,
        needsVerificationEmail: state.needsVerificationEmail,
      ),
    );
  }
}
