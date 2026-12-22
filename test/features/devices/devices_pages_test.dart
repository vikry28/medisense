import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/models/device.dart';
import 'package:medisense_app/core/models/measurement.dart';
import 'package:medisense_app/core/models/user.dart';
import 'package:medisense_app/core/service/realtime_service.dart';
import 'package:medisense_app/core/storage/cache_store.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/core/ui/widgets/app_header.dart';
import 'package:medisense_app/core/ui/widgets/slide_to_start_button.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:medisense_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:medisense_app/features/devices/domain/devices_repository.dart';
import 'package:medisense_app/features/devices/presentation/cubit/devices_cubit.dart';
import 'package:medisense_app/features/devices/presentation/pages/devices_page.dart';
import 'package:medisense_app/features/devices/presentation/pages/pair_device_page.dart';
import 'package:medisense_app/features/measurements/domain/measurements_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockDevicesRepository extends Mock implements DevicesRepository {}

class _MockMeasurementsRepository extends Mock
    implements MeasurementsRepository {}

class _MockRealtimeService extends Mock implements RealtimeService {}

class _MockCacheStore extends Mock implements CacheStore {}

class _MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  final GetIt sl = GetIt.instance;
  late _MockDevicesRepository devicesRepository;
  late _MockMeasurementsRepository measurementsRepository;
  late _MockRealtimeService realtimeService;
  late _MockCacheStore cacheStore;
  late _MockAuthBloc authBloc;
  late DevicesCubit devicesCubit;

  setUp(() async {
    await sl.reset();
    devicesRepository = _MockDevicesRepository();
    measurementsRepository = _MockMeasurementsRepository();
    realtimeService = _MockRealtimeService();
    cacheStore = _MockCacheStore();
    authBloc = _MockAuthBloc();

    final DateTime now = DateTime(2026, 12, 9);
    final User user = User(
      id: 'u1',
      name: 'Theresa',
      email: 'theresa@medisense.local',
      role: 'USER',
      timezone: 'Asia/Jakarta',
      emailVerified: true,
      createdAt: now,
      updatedAt: now,
    );

    final List<Device> devices = <Device>[
      Device(
        id: 'd1',
        deviceCode: 'ESP32-001',
        name: 'Index Scale Pro',
        type: 'ESP32',
        status: DeviceStatus.online,
        lastSeenAt: now,
        createdAt: now,
        updatedAt: now,
      ),
      Device(
        id: 'd2',
        deviceCode: 'ESP32-003',
        name: 'Pulse Pro Mini',
        type: 'ESP32',
        status: DeviceStatus.offline,
        lastSeenAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    when(() => authBloc.state).thenReturn(AuthState.authenticated(user));
    when(() => authBloc.stream)
        .thenAnswer((_) => const Stream<AuthState>.empty());
    when(() => realtimeService.deviceStatuses)
        .thenAnswer((_) => const Stream<DeviceStatusEvent>.empty());
    when(() => cacheStore.read(any())).thenAnswer((_) async => null);
    when(() => cacheStore.write(any(), any())).thenAnswer((_) async {});
    when(() => devicesRepository.cached()).thenAnswer((_) async => null);
    when(() => devicesRepository.list()).thenAnswer((_) async => devices);
    when(() => measurementsRepository.latest(deviceId: any(named: 'deviceId')))
        .thenAnswer(
          (_) async => Measurement(
            id: 'm1',
            deviceId: 'd2',
            messageId: 'msg-1',
            heartRate: 85,
            spo2: 98,
            temperature: 36.7,
            signalQuality: SignalQuality.good,
            measuredAt: now,
            receivedAt: now,
          ),
        );

    sl.registerLazySingleton<MeasurementsRepository>(
      () => measurementsRepository,
    );

    devicesCubit = DevicesCubit(
      devices: devicesRepository,
      realtime: realtimeService,
      cache: cacheStore,
    );
    await devicesCubit.load();
  });

  tearDown(() async {
    await devicesCubit.close();
    await sl.reset();
  });

  Widget wrap(Widget child, {ThemeData? theme}) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<DevicesCubit>.value(value: devicesCubit),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: child,
      ),
    );
  }

  testWidgets(
    'DevicesPage renders My Devices showcase cards and Connect button',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrap(const DevicesPage()));
      await tester.pumpAndSettle();

      expect(find.byType(AppHeader), findsOneWidget);
      expect(find.text('My Devices'), findsOneWidget);
      expect(find.text('Index Scale Pro'), findsOneWidget);
      expect(find.text('Pulse Pro Mini'), findsOneWidget);
      // Only shown inside the offline device card (Pulse Pro Mini), not the online one.
      expect(find.text('Connect New Device'), findsOneWidget);
      expect(find.text('Oxygen'), findsNWidgets(2));
      expect(find.text('Pulse'), findsNWidgets(2));
    },
  );

  testWidgets(
    'PairDevicePage renders hero image, dark card, and Connect slider in dark mode',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrap(const PairDevicePage(), theme: AppTheme.dark()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppHeader), findsOneWidget);
      expect(find.text('Pulse Pro Mini'), findsOneWidget);
      expect(find.text('Pulse and Oxygen Saturation'), findsOneWidget);
      expect(find.text('Pair Device'), findsOneWidget);
      expect(find.byType(SlideToStartButton), findsOneWidget);
      expect(find.byIcon(Icons.bluetooth), findsOneWidget);
    },
  );
}
