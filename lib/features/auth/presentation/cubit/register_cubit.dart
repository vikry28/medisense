import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/app_exception.dart';
import '../../domain/auth_repository.dart';

class RegisterState extends Equatable {
  const RegisterState({this.submitting = false, this.error, this.outcome});

  final bool submitting;
  final String? error;
  final RegisterOutcome? outcome;

  @override
  List<Object?> get props => <Object?>[submitting, error, outcome?.user.id];
}

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository) : super(const RegisterState());

  final AuthRepository _repository;

  Future<void> submit({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isClosed || state.submitting) return;
    emit(const RegisterState(submitting: true));

    try {
      final outcome = await _repository.register(
        name: name,
        email: email,
        password: password,
      );
      if (isClosed) return;
      emit(RegisterState(outcome: outcome));
    } on AppException catch (error) {
      if (isClosed) return;
      emit(RegisterState(error: error.userMessage));
    } on Object {
      if (isClosed) return;
      emit(const RegisterState(error: 'Pendaftaran gagal. Coba lagi.'));
    }
  }
}
