import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/app_exception.dart';
import '../../../../core/models/user.dart';
import '../../domain/auth_repository.dart';

class VerifyEmailState extends Equatable {
  const VerifyEmailState({
    this.submitting = false,
    this.resending = false,
    this.error,
    this.info,
    this.user,
    this.resendAfterSeconds = 60,
    this.attemptsRemaining,
  });

  final bool submitting;
  final bool resending;
  final String? error;
  final String? info;
  final User? user;
  final int resendAfterSeconds;
  final int? attemptsRemaining;

  @override
  List<Object?> get props => <Object?>[
    submitting,
    resending,
    error,
    info,
    user?.id,
    resendAfterSeconds,
    attemptsRemaining,
  ];
}

class VerifyEmailCubit extends Cubit<VerifyEmailState> {
  VerifyEmailCubit(this._repository) : super(const VerifyEmailState());

  final AuthRepository _repository;

  Future<void> submit({required String email, required String otp}) async {
    if (state.submitting) return;
    emit(
      VerifyEmailState(
        submitting: true,
        resendAfterSeconds: state.resendAfterSeconds,
      ),
    );

    try {
      final user = await _repository.verifyEmail(email: email, otp: otp);
      emit(VerifyEmailState(user: user));
    } on AppException catch (error) {
      emit(
        VerifyEmailState(
          error: error.userMessage,
          resendAfterSeconds: state.resendAfterSeconds,
          attemptsRemaining: error.attemptsRemaining,
        ),
      );
    }
  }

  Future<void> resend(String email) async {
    if (state.resending) return;
    emit(
      VerifyEmailState(
        resending: true,
        resendAfterSeconds: state.resendAfterSeconds,
        attemptsRemaining: state.attemptsRemaining,
      ),
    );

    try {
      final outcome = await _repository.resendVerification(email: email);
      emit(
        VerifyEmailState(
          info: 'A new code has been sent to $email.',
          resendAfterSeconds: outcome.resendAfterSeconds,
        ),
      );
    } on AppException catch (error) {
      emit(
        VerifyEmailState(
          error: error.userMessage,
          resendAfterSeconds:
              error.retryAfterSeconds ?? state.resendAfterSeconds,
          attemptsRemaining: state.attemptsRemaining,
        ),
      );
    }
  }
}
