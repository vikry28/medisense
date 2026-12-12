import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/app_exception.dart';
import '../../../../core/models/user.dart';
import '../../domain/auth_repository.dart';

class LoginState extends Equatable {
  const LoginState({
    this.submitting = false,
    this.error,
    this.needsVerificationEmail,
    this.resendAfterSeconds = 60,
    this.user,
  });

  final bool submitting;
  final String? error;
  final String? needsVerificationEmail;
  final int resendAfterSeconds;
  final User? user;

  bool get needsVerification => needsVerificationEmail != null;

  @override
  List<Object?> get props => <Object?>[
    submitting,
    error,
    needsVerificationEmail,
    resendAfterSeconds,
    user?.id,
  ];
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(const LoginState());

  final AuthRepository _repository;

  Future<void> submit({required String email, required String password}) async {
    if (state.submitting) return;
    emit(const LoginState(submitting: true));

    try {
      final user = await _repository.login(email: email, password: password);
      emit(LoginState(user: user));
    } on AppException catch (error) {
      if (error.isEmailNotVerified) {
        emit(
          LoginState(
            error: error.userMessage,
            needsVerificationEmail: error.email ?? email.trim(),
            resendAfterSeconds: error.resendAfterSeconds ?? 60,
          ),
        );
      } else {
        emit(LoginState(error: error.userMessage));
      }
    }
  }

  void clearError() {
    if (state.error == null) return;
    emit(LoginState(needsVerificationEmail: state.needsVerificationEmail));
  }
}
