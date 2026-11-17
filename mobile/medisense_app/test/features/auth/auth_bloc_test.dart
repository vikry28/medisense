import 'package:flutter_test/flutter_test.dart';
import 'package:medisense_app/core/models/user.dart';
import 'package:medisense_app/features/auth/domain/auth_repository.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

User _user() {
  return User(
    id: 'user-1',
    name: 'Ada Lovelace',
    email: 'ada@example.com',
    role: 'USER',
    timezone: 'UTC',
    emailVerified: true,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  late _MockAuthRepository repository;
  late AuthBloc bloc;

  setUp(() {
    repository = _MockAuthRepository();
    when(() => repository.onSessionExpired)
        .thenAnswer((_) => const Stream<void>.empty());
    bloc = AuthBloc(repository);
  });

  tearDown(() async {
    await bloc.close();
  });

  test('restoreSession signs the user in when a session exists', () async {
    final User user = _user();
    when(() => repository.restoreSession()).thenAnswer((_) async => user);

    final Future<AuthState> authenticated = bloc.stream.firstWhere(
      (AuthState state) => state.isAuthenticated,
    );
    bloc.add(const AuthStarted());

    final AuthState state = await authenticated;
    expect(state.user?.id, user.id);
  });

  test('restoreSession lands on sign-in when there is no session', () async {
    when(() => repository.restoreSession()).thenAnswer((_) async => null);

    final Future<AuthState> signedOut = bloc.stream.firstWhere(
      (AuthState state) => state.status == AuthStatus.unauthenticated,
    );
    bloc.add(const AuthStarted());

    final AuthState state = await signedOut;
    expect(state.user, isNull);
    expect(state.message, isNull);
  });

  test('logout forwards the supplied message to the sign-in screen', () async {
    when(() => repository.logout()).thenAnswer((_) async {});

    final Future<AuthState> signedOut = bloc.stream.firstWhere(
      (AuthState state) => state.status == AuthStatus.unauthenticated,
    );
    bloc.add(const AuthLogoutRequested(message: 'Password updated.'));

    final AuthState state = await signedOut;
    expect(state.message, 'Password updated.');
    verify(() => repository.logout()).called(1);
  });

  test('logout of all sessions calls the matching repository method', () async {
    when(() => repository.logoutAll()).thenAnswer((_) async {});

    final Future<AuthState> signedOut = bloc.stream.firstWhere(
      (AuthState state) => state.status == AuthStatus.unauthenticated,
    );
    bloc.add(const AuthLogoutRequested(allSessions: true));

    await signedOut;
    verify(() => repository.logoutAll()).called(1);
    verifyNever(() => repository.logout());
  });
}
