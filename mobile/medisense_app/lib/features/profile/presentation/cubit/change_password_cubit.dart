import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/profile_repository.dart';

class ChangePasswordState {
  const ChangePasswordState({
    this.submitting = false,
    this.error,
    this.done = false,
  });

  final bool submitting;
  final String? error;
  final bool done;

  ChangePasswordState copyWith({
    bool? submitting,
    String? error,
    bool clearError = false,
    bool? done,
  }) {
    return ChangePasswordState(
      submitting: submitting ?? this.submitting,
      error: clearError ? null : (error ?? this.error),
      done: done ?? this.done,
    );
  }
}

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._repository) : super(const ChangePasswordState());

  final ProfileRepository _repository;

  Future<bool> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (isClosed || state.submitting) return false;

    if (currentPassword.isEmpty) {
      emit(state.copyWith(error: 'Enter your current password.'));
      return false;
    }
    final String? passwordError = validatePassword(newPassword);
    if (passwordError != null) {
      emit(state.copyWith(error: passwordError));
      return false;
    }
    if (newPassword != confirmPassword) {
      emit(state.copyWith(error: 'New passwords do not match.'));
      return false;
    }
    if (newPassword == currentPassword) {
      emit(
        state.copyWith(
          error: 'Choose a password that differs from the current one.',
        ),
      );
      return false;
    }

    emit(state.copyWith(submitting: true, clearError: true));
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (isClosed) return true;
      emit(state.copyWith(submitting: false, done: true));
      return true;
    } on Object catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          submitting: false,
          error: describeError(
            error,
            fallback: 'Could not change your password.',
          ),
        ),
      );
      return false;
    }
  }
}
