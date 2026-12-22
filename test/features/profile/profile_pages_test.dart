import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/models/user.dart';
import 'package:medisense_app/core/storage/cache_store.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/core/ui/theme_cubit.dart';
import 'package:medisense_app/core/ui/widgets/app_header.dart';
import 'package:medisense_app/core/ui/widgets/app_text_field.dart';
import 'package:medisense_app/features/auth/domain/auth_repository.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:medisense_app/features/profile/domain/profile_repository.dart';
import 'package:medisense_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:medisense_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:medisense_app/features/profile/presentation/pages/profile_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockCacheStore extends Mock implements CacheStore {}

void main() {
  final GetIt sl = GetIt.instance;
  late _MockProfileRepository profileRepository;
  late _MockAuthBloc authBloc;
  late _MockCacheStore cacheStore;
  late User testUser;

  setUp(() async {
    await sl.reset();
    profileRepository = _MockProfileRepository();
    authBloc = _MockAuthBloc();
    cacheStore = _MockCacheStore();
    testUser = User(
      id: 'user-1',
      name: 'Ralph Edwards',
      email: 'ralph@medisense.local',
      role: 'USER',
      timezone: 'Asia/Jakarta',
      emailVerified: true,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

    when(() => authBloc.state).thenReturn(AuthState.authenticated(testUser));
    when(() => authBloc.stream)
        .thenAnswer((_) => const Stream<AuthState>.empty());
    when(() => cacheStore.write(any(), any())).thenAnswer((_) async {});

    sl.registerFactory<ProfileCubit>(
      () => ProfileCubit(
        repository: profileRepository,
        onUserUpdated: (_) {},
        initialUser: testUser,
      ),
    );
    sl.registerLazySingleton<AuthRepository>(() => _MockAuthRepository());
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget wrap(Widget child, {ThemeData? theme}) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(cache: cacheStore)),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: child,
      ),
    );
  }

  testWidgets('ProfilePage renders AppHeader, hero card, and theme switcher', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrap(const ProfilePage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AppHeader), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Ralph Edwards'), findsNWidgets(2));
    expect(find.text('Informasi Akun'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(3));
    expect(find.text('Sistem'), findsOneWidget);
    expect(find.text('Terang'), findsOneWidget);
    expect(find.text('Gelap'), findsOneWidget);

    await tester.tap(find.text('Gelap'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('EditProfilePage uses AppHeader and AppTextField and saves', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(
      () => profileRepository.update(
        name: any(named: 'name'),
        timezone: any(named: 'timezone'),
      ),
    ).thenAnswer(
      (_) async => User(
        id: testUser.id,
        name: 'Ralph Updated',
        email: testUser.email,
        role: testUser.role,
        timezone: testUser.timezone,
        emailVerified: true,
        createdAt: testUser.createdAt,
        updatedAt: testUser.updatedAt,
      ),
    );

    await tester.pumpWidget(
      wrap(const EditProfilePage(), theme: AppTheme.dark()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppHeader), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.byType(AppTextField), findsNWidgets(3));

    final Finder nameField = find.byType(TextFormField).first;
    await tester.enterText(nameField, 'Ralph Updated');
    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();

    verify(() => profileRepository.update(name: 'Ralph Updated')).called(1);
  });
}
