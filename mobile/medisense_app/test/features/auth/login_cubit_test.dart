import 'package:flutter_test/flutter_test.dart';
import 'package:medisense_app/core/logging/app_exception.dart';
import 'package:medisense_app/core/models/user.dart';
import 'package:medisense_app/features/auth/domain/auth_repository.dart';
import 'package:medisense_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

User _user() {
  final DateTime now = DateTime.utc(2026, 1, 1);
  return User(
    id: 'user-1',
    name: 'Demo User',
    email: 'demo@medisense.local',
    role: 'USER',
    timezone: 'Asia/Jakarta',
    emailVerified: true,
    hasPassword: false,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late _MockAuthRepository repository;
  late LoginCubit cubit;

  setUp(() {
    repository = _MockAuthRepository();
    when(() => repository.onSessionExpired)
        .thenAnswer((_) => const Stream<void>.empty());
    cubit = LoginCubit(repository);
  });

  tearDown(() => cubit.close());

  test('Google sign-in stores the authenticated user', () async {
    when(() => repository.signInWithGoogle()).thenAnswer((_) async => _user());

    await cubit.submitGoogle();

    expect(cubit.state.user?.id, 'user-1');
    expect(cubit.state.method, LoginMethod.google);
    expect(cubit.state.error, isNull);
  });

  test('a cancelled Google flow clears the busy state silently', () async {
    when(() => repository.signInWithGoogle()).thenThrow(
      const AppException(
        message: 'Login Google dibatalkan.',
        code: 'AUTH_GOOGLE_CANCELLED',
        kind: AppErrorKind.cancelled,
      ),
    );

    await cubit.submitGoogle();

    expect(cubit.state.submitting, isFalse);
    expect(cubit.state.error, isNull);
    expect(cubit.state.user, isNull);
  });

  test('passkey sign-in surfaces a server configuration error', () async {
    when(() => repository.signInWithPasskey()).thenThrow(
      const AppException(
        message: 'Passkey sign-in is not configured on this server.',
        code: 'AUTH_PASSKEY_NOT_CONFIGURED',
      ),
    );

    await cubit.submitPasskey();

    expect(cubit.state.method, LoginMethod.passkey);
    expect(cubit.state.error, 'Login biometrik belum dikonfigurasi di server.');
  });

  test(
    'password login keeps the existing error copy and verification flow',
    () async {
      when(
        () => repository.login(
          email: 'demo@medisense.local',
          password: 'Demo1234!',
        ),
      ).thenThrow(
        const AppException(
          message: 'Invalid email or password.',
          code: 'AUTH_INVALID_CREDENTIALS',
          statusCode: 401,
          kind: AppErrorKind.api,
        ),
      );

      await cubit.submit(email: 'demo@medisense.local', password: 'Demo1234!');

      expect(cubit.state.method, LoginMethod.password);
      expect(cubit.state.error, 'Incorrect email or password.');
    },
  );

  test('unverified password login exposes the verification email', () async {
    when(
      () => repository.login(
        email: 'demo@medisense.local',
        password: 'Demo1234!',
      ),
    ).thenThrow(
      const AppException(
        message: 'Email is not verified.',
        code: 'AUTH_EMAIL_NOT_VERIFIED',
        statusCode: 403,
        kind: AppErrorKind.api,
        details: <String, dynamic>{
          'email': 'demo@medisense.local',
          'resendAfterSeconds': 45,
        },
      ),
    );

    await cubit.submit(email: 'demo@medisense.local', password: 'Demo1234!');

    expect(cubit.state.needsVerificationEmail, 'demo@medisense.local');
    expect(cubit.state.resendAfterSeconds, 45);
  });
}
