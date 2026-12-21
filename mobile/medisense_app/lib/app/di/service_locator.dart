import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/service/medisense_ai_service.dart';
import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../core/network/auth_interceptor.dart';
import '../../core/network/logging_interceptor.dart';
import '../../core/network/session_events.dart';
import '../../core/network/session_manager.dart';
import '../../core/network/token_store.dart';
import '../../core/ui/widgets/onboarding_gate.dart';
import '../../core/permissions/notification_permission.dart';
import '../../core/service/push_service.dart';
import '../../core/service/push_token_registrar.dart';
import '../../core/service/realtime_service.dart';
import '../../core/storage/cache_store.dart';
import '../../core/ui/theme_cubit.dart';
import '../../features/alerts/data/alerts_repository_impl.dart';
import '../../features/alerts/domain/alerts_repository.dart';
import '../../features/alerts/presentation/cubit/alert_config_cubit.dart';
import '../../features/alerts/presentation/cubit/alerts_cubit.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/data/google_auth_service.dart';
import '../../features/auth/data/passkey_service.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/auth/presentation/cubit/verify_email_cubit.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/devices/data/devices_repository_impl.dart';
import '../../features/devices/domain/devices_repository.dart';
import '../../features/devices/presentation/cubit/devices_cubit.dart';
import '../../features/ecg/data/ecg_repository_impl.dart';
import '../../features/ecg/domain/ecg_repository.dart';
import '../../features/history/presentation/cubit/ecg_history_cubit.dart';
import '../../features/history/presentation/cubit/history_cubit.dart';
import '../../features/measurements/data/measurements_repository_impl.dart';
import '../../features/measurements/domain/measurements_repository.dart';
import '../../features/notifications/data/notifications_repository_impl.dart';
import '../../features/profile/data/profile_repository_impl.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/cubit/change_password_cubit.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/telemetry/presentation/cubit/live_telemetry_cubit.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<AuthBloc>()) return;

  await Hive.initFlutter();
  final Box<dynamic> cacheBox = await Hive.openBox<dynamic>('medisense_cache');
  final Box<dynamic> settingsBox = await Hive.openBox<dynamic>(
    'medisense_settings',
  );

  final CacheStore cacheStore = HiveCacheStore(cacheBox);
  final CacheStore settingsStore = HiveCacheStore(settingsBox);
  getIt.registerSingleton<CacheStore>(cacheStore);
  getIt.registerSingleton<CacheStore>(settingsStore, instanceName: 'settings');

  final ThemeCubit themeCubit = ThemeCubit(cache: settingsStore);
  await themeCubit.load();
  getIt.registerSingleton<ThemeCubit>(themeCubit);

  final OnboardingGate onboardingGate = OnboardingGate(settingsStore);
  await onboardingGate.load();
  getIt.registerSingleton<OnboardingGate>(onboardingGate);

  final Dio refreshDio = _buildDio();
  final SessionEvents sessionEvents = SessionEvents();
  final SessionManager sessionManager = SessionManager(
    store: SecureTokenStore(),
    refreshDio: refreshDio,
    events: sessionEvents,
  );
  final Dio dio = _buildDio();
  dio.interceptors.add(AuthInterceptor(session: sessionManager, dio: dio));
  final ApiClient apiClient = ApiClient(dio);

  final AuthRepository authRepository = AuthRepositoryImpl(
    api: apiClient,
    session: sessionManager,
    cache: cacheStore,
    googleAuth: GoogleAuthService(),
    passkeys: PasskeyService(),
  );
  final AuthBloc authBloc = AuthBloc(authRepository);
  getIt.registerSingleton<AuthBloc>(authBloc);

  final RealtimeService realtime = RealtimeService(
    session: sessionManager,
    onSessionExpired: () => authBloc.add(const AuthSessionExpired()),
  );
  getIt.registerSingleton<RealtimeService>(realtime);

  final DevicesRepository devicesRepository = DevicesRepositoryImpl(
    api: apiClient,
    realtime: realtime,
    cache: cacheStore,
  );
  final MeasurementsRepository measurementsRepository =
      MeasurementsRepositoryImpl(apiClient);
  final EcgRepository ecgRepository = EcgRepositoryImpl(apiClient);
  final AlertsRepository alertsRepository = AlertsRepositoryImpl(
    api: apiClient,
    realtime: realtime,
  );
  final ProfileRepository profileRepository = ProfileRepositoryImpl(apiClient);
  final PushTokenRegistrar pushTokenRegistrar = NotificationsRepositoryImpl(
    apiClient,
  );

  getIt.registerSingleton<DevicesRepository>(devicesRepository);
  getIt.registerSingleton<MeasurementsRepository>(measurementsRepository);
  getIt.registerSingleton<EcgRepository>(ecgRepository);
  getIt.registerSingleton<AlertsRepository>(alertsRepository);
  getIt.registerSingleton<ProfileRepository>(profileRepository);
  getIt.registerLazySingleton<MediSenseAiService>(() => MediSenseAiService());

  getIt.registerSingleton<DevicesCubit>(
    DevicesCubit(
      devices: devicesRepository,
      realtime: realtime,
      cache: cacheStore,
    ),
  );
  getIt.registerSingleton<AlertsCubit>(AlertsCubit(alertsRepository));

  getIt.registerFactory<LoginCubit>(() => LoginCubit(authRepository));
  getIt.registerFactory<RegisterCubit>(() => RegisterCubit(authRepository));
  getIt.registerFactory<VerifyEmailCubit>(
    () => VerifyEmailCubit(authRepository),
  );
  getIt.registerFactory<ForgotPasswordCubit>(
    () => ForgotPasswordCubit(authRepository),
  );
  getIt.registerFactory<DashboardCubit>(
    () => DashboardCubit(
      measurements: measurementsRepository,
      ecg: ecgRepository,
      realtime: realtime,
      cache: cacheStore,
    ),
  );
  getIt.registerFactory<HistoryCubit>(
    () => HistoryCubit(measurementsRepository),
  );
  getIt.registerFactory<EcgHistoryCubit>(() => EcgHistoryCubit(ecgRepository));
  getIt.registerFactory<LiveTelemetryCubit>(
    () => LiveTelemetryCubit(
      measurements: measurementsRepository,
      ecg: ecgRepository,
      realtime: realtime,
    ),
  );
  getIt.registerFactory<AlertConfigCubit>(
    () => AlertConfigCubit(alertsRepository),
  );
  getIt.registerFactory<ChangePasswordCubit>(
    () => ChangePasswordCubit(profileRepository),
  );
  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      repository: profileRepository,
      initialUser: authBloc.state.user,
      onUserUpdated: (user) => authBloc.add(AuthUserUpdated(user)),
    ),
  );

  getIt.registerLazySingleton<NotificationPermissionService>(
    () => const NotificationPermissionService(),
  );
  getIt.registerLazySingleton<PushService>(
    () => PushService(
      permissions: getIt<NotificationPermissionService>(),
      tokenRegistrar: pushTokenRegistrar,
    ),
  );
}

Dio _buildDio() {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiRoot,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: const <String, dynamic>{'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(LoggingInterceptor());
  return dio;
}
