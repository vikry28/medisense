import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/app_exception.dart';
import '../../domain/auth_repository.dart';

enum ForgotPasswordStatus {
  initial,
  submitting,
  codeSent,
  resetSuccess,
  failure,
}

enum ForgotPasswordAction { none, requestCode, resetPassword }

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.initial,
    this.error,
    this.action = ForgotPasswordAction.none,
  });

  final ForgotPasswordStatus status;
  final String? error;
  final ForgotPasswordAction action;

  bool get submitting => status == ForgotPasswordStatus.submitting;
  bool get requestingCode =>
      submitting && action == ForgotPasswordAction.requestCode;
  bool get resettingPassword =>
      submitting && action == ForgotPasswordAction.resetPassword;

  ForgotPasswordState copyWith({
    ForgotPasswordStatus? status,
    String? error,
    ForgotPasswordAction? action,
    bool clearError = false,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      error: clearError ? null : error ?? this.error,
      action: action ?? this.action,
    );
  }

  @override
  List<Object?> get props => <Object?>[status, error, action];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._repository) : super(const ForgotPasswordState());

  final AuthRepository _repository;

  Future<void> submit(String email) async {
    if (isClosed || state.submitting) return;
    emit(
      state.copyWith(
        status: ForgotPasswordStatus.submitting,
        action: ForgotPasswordAction.requestCode,
        clearError: true,
      ),
    );
    try {
      await _repository.requestPasswordReset(email: email.trim());
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.codeSent,
          action: ForgotPasswordAction.requestCode,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          error: error.userMessage,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          error: 'Gagal mengirim kode reset kata sandi. Coba lagi.',
        ),
      );
    }
  }

  Future<void> reset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    if (isClosed || state.submitting) return;
    emit(
      state.copyWith(
        status: ForgotPasswordStatus.submitting,
        action: ForgotPasswordAction.resetPassword,
        clearError: true,
      ),
    );
    try {
      await _repository.resetPassword(
        email: email.trim(),
        code: code.trim(),
        newPassword: newPassword,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.resetSuccess,
          action: ForgotPasswordAction.resetPassword,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          error: error.userMessage,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          error: 'Gagal mengatur ulang kata sandi. Coba lagi.',
        ),
      );
    }
  }
}
