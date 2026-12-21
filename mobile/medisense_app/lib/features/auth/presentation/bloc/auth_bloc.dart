import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/app_exception.dart';
import '../../domain/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState.restoring()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignedIn>((event, emit) {
      emit(AuthState.authenticated(event.user));
    });
    on<AuthSignedOut>((event, emit) {
      emit(AuthState.unauthenticated(message: event.message));
    });
    on<AuthSessionExpired>((event, emit) {
      emit(
        AuthState.unauthenticated(
          message: 'Your session has expired. Please sign in again.',
        ),
      );
    });
    on<AuthUserUpdated>((event, emit) {
      emit(state.copyWith(user: event.user));
    });
    on<AuthMessageCleared>((event, emit) {
      emit(state.copyWith(clearMessage: true));
    });
    on<AuthLogoutRequested>(_onLogoutRequested);

    _sessionSubscription = _repository.onSessionExpired.listen((_) {
      add(const AuthSessionExpired());
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<void> _sessionSubscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthState.restoring());
    try {
      final user = await _repository.restoreSession();
      if (isClosed) return;
      if (user == null) {
        emit(AuthState.unauthenticated());
      } else {
        emit(AuthState.authenticated(user));
      }
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        AuthState.unauthenticated(
          message: error.isOffline ? error.userMessage : null,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(AuthState.unauthenticated());
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(signingOut: true));
    try {
      if (event.allSessions) {
        await _repository.logoutAll();
      } else {
        await _repository.logout();
      }
    } on Object {
      // Local state is cleared regardless of the network result.
    }
    if (isClosed) return;
    emit(AuthState.unauthenticated(message: event.message));
  }

  @override
  Future<void> close() async {
    await _sessionSubscription.cancel();
    return super.close();
  }
}
