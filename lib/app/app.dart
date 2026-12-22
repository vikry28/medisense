import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/logging/firebase_bootstrap.dart';
import '../core/ui/widgets/onboarding_gate.dart';
import '../core/service/push_service.dart';
import '../core/service/realtime_service.dart';
import '../core/ui/app_theme.dart';
import '../core/ui/theme_cubit.dart';
import '../features/alerts/presentation/cubit/alerts_cubit.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/devices/presentation/cubit/devices_cubit.dart';
import 'di/service_locator.dart';
import 'router/app_router.dart';

class MediSenseApp extends StatefulWidget {
  const MediSenseApp({super.key});

  @override
  State<MediSenseApp> createState() => _MediSenseAppState();
}

class _MediSenseAppState extends State<MediSenseApp> {
  late final GoRouter _router;
  late final StreamSubscription<AuthState> _authSubscription;
  AuthStatus _lastStatus = AuthStatus.restoring;

  @override
  void initState() {
    super.initState();
    final AuthBloc auth = getIt<AuthBloc>();
    _router = buildAppRouter(
      authBloc: auth,
      onboardingGate: getIt<OnboardingGate>(),
    );
    _authSubscription = auth.stream.listen(_onAuthChanged);
    auth.add(const AuthStarted());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(getIt<PushService>().initialize(_router));
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _router.dispose();
    super.dispose();
  }

  void _onAuthChanged(AuthState state) {
    final bool signedIn =
        state.status == AuthStatus.authenticated &&
        _lastStatus != AuthStatus.authenticated;
    final bool signedOut =
        state.status == AuthStatus.unauthenticated &&
        _lastStatus != AuthStatus.unauthenticated;
    _lastStatus = state.status;

    if (signedIn) {
      unawaited(FirebaseBootstrap.setUserId(state.user?.id));
      unawaited(FirebaseBootstrap.logEvent('login'));
      // Register the FCM token now that an authenticated session exists.
      unawaited(getIt<PushService>().onSignedIn());
    }

    if (!signedOut) return;

    unawaited(FirebaseBootstrap.setUserId(null));
    unawaited(getIt<PushService>().onSignedOut());
    // Drop per-user live state so the next sign-in starts clean.
    getIt<RealtimeService>().disconnect();
    getIt<DevicesCubit>().reset();
    getIt<AlertsCubit>().reset();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthBloc>.value(value: getIt<AuthBloc>()),
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<DevicesCubit>.value(value: getIt<DevicesCubit>()),
        BlocProvider<AlertsCubit>.value(value: getIt<AlertsCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (BuildContext context, ThemeMode mode) {
          return MaterialApp.router(
            title: 'MediSense',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
