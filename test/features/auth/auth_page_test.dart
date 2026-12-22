import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/core/ui/widgets/slide_to_start_button.dart';
import 'package:medisense_app/features/auth/domain/auth_repository.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:medisense_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:medisense_app/features/auth/presentation/cubit/register_cubit.dart';
import 'package:medisense_app/features/auth/presentation/pages/auth_page.dart';
import 'package:medisense_app/features/auth/presentation/widgets/auth_segmented_tabs.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late LoginCubit login;
  late RegisterCubit register;
  late AuthBloc auth;

  setUp(() {
    repository = _MockAuthRepository();
    when(() => repository.onSessionExpired)
        .thenAnswer((_) => const Stream<void>.empty());
    login = LoginCubit(repository);
    register = RegisterCubit(repository);
    auth = AuthBloc(repository);
  });

  tearDown(() async {
    await login.close();
    await register.close();
    await auth.close();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuthPage(
          initialMode: AuthMode.login,
          loginCubit: login,
          registerCubit: register,
          authBloc: auth,
        ),
        // Widget tests use the Ahem font (one em per glyph), which makes the
        // exact Indonesian copy appear much wider than it does with Inter.
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(0.5)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the Indonesian sign-in screen', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.text('Email atau ID Medis'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Ingat Saya'), findsOneWidget);
    expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
    expect(find.text('GESER UNTUK MASUK'), findsOneWidget);
    expect(find.text('Atau lanjutkan dengan'), findsOneWidget);
    expect(
      find.text('Terkoneksi aman dengan enkripsi AES-256 IoT Healthcare'),
      findsOneWidget,
    );
  });

  testWidgets('switches to the registration form in place', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Nama Lengkap *'), findsOneWidget);
    expect(find.text('Alamat Email *'), findsOneWidget);
    expect(find.text('Min. 8 Karakter'), findsOneWidget);
    expect(find.text('Konfirmasi Kata Sandi *'), findsOneWidget);
    expect(find.text('Daftar Sekarang →'), findsOneWidget);
    expect(find.text('Sudah memiliki akun?'), findsOneWidget);
    expect(find.text('Masuk di sini'), findsOneWidget);
    expect(find.text('Atau lanjutkan dengan'), findsNothing);
  });

  testWidgets('shows the HTML validation copy after an invalid swipe', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    await tester.drag(find.byType(SlideToStartButton), const Offset(240, 0));
    await tester.pumpAndSettle();

    expect(find.text('Email atau ID medis tidak valid'), findsOneWidget);
    expect(find.text('Kata sandi minimal 8 karakter'), findsOneWidget);
  });

  testWidgets('password visibility toggle uses Indonesian tooltips', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    expect(find.byTooltip('Lihat kata sandi'), findsOneWidget);
    await tester.tap(find.byTooltip('Lihat kata sandi'));
    await tester.pump();

    expect(find.byTooltip('Sembunyikan kata sandi'), findsOneWidget);
  });
}
