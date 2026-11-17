import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ui/app_theme.dart';
import '../../core/ui/widgets/empty_state.dart';
import '../../features/alerts/presentation/pages/alert_config_page.dart';
import '../../features/alerts/presentation/pages/alerts_page.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/devices/presentation/pages/device_detail_page.dart';
import '../../features/devices/presentation/pages/devices_page.dart';
import '../../features/devices/presentation/pages/pair_device_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/profile/presentation/pages/change_password_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../shell/app_shell.dart';

const Duration _splashMinimum = Duration(milliseconds: 1500);

GoRouter buildAppRouter({required AuthBloc authBloc}) {
  final _SplashGate gate = _SplashGate(_splashMinimum);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _AuthRefresh(authBloc.stream, gate),
    redirect: (BuildContext context, GoRouterState state) {
      final AuthState auth = authBloc.state;
      final String location = state.matchedLocation;
      final bool onSplash = location == '/splash';
      final bool onAuthRoute =
          location == '/login' ||
          location == '/register' ||
          location == '/verify-email';

      if (!gate.isReady || auth.status == AuthStatus.restoring) {
        return onSplash ? null : '/splash';
      }

      if (auth.status == AuthStatus.unauthenticated) {
        return onAuthRoute ? null : '/login';
      }

      return onSplash || onAuthRoute ? '/dashboard' : null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterPage(),
      ),
      GoRoute(
        path: '/verify-email',
        name: 'verify-email',
        builder: (BuildContext context, GoRouterState state) =>
            VerifyEmailPage(email: state.uri.queryParameters['email'] ?? ''),
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) => AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/dashboard',
                name: 'dashboard',
                builder: (BuildContext context, GoRouterState state) =>
                    const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/history',
                name: 'history',
                builder: (BuildContext context, GoRouterState state) =>
                    const HistoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/alerts',
                name: 'alerts',
                builder: (BuildContext context, GoRouterState state) =>
                    const AlertsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (BuildContext context, GoRouterState state) =>
                    const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/devices',
        name: 'devices',
        builder: (BuildContext context, GoRouterState state) =>
            const DevicesPage(),
        routes: <RouteBase>[
          GoRoute(
            path: 'pair',
            name: 'device-pair',
            builder: (BuildContext context, GoRouterState state) =>
                const PairDevicePage(),
          ),
          GoRoute(
            path: ':id',
            name: 'device-detail',
            builder: (BuildContext context, GoRouterState state) =>
                DeviceDetailPage(deviceId: state.pathParameters['id'] ?? ''),
          ),
        ],
      ),
      GoRoute(
        path: '/alerts/config',
        name: 'alert-config',
        builder: (BuildContext context, GoRouterState state) =>
            const AlertConfigPage(),
      ),
      GoRoute(
        path: '/profile/password',
        name: 'change-password',
        builder: (BuildContext context, GoRouterState state) =>
            const ChangePasswordPage(),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) =>
        _RouteNotFound(location: state.uri.toString()),
  );
}

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Stream<AuthState> stream, this._gate) {
    _subscription = stream.listen((AuthState _) => notifyListeners());
    _gate.addListener(notifyListeners);
  }

  final _SplashGate _gate;
  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    _gate.removeListener(notifyListeners);
    super.dispose();
  }
}

class _SplashGate extends ChangeNotifier {
  _SplashGate(Duration minimum) {
    _ready = minimum == Duration.zero;
    if (_ready) return;
    _timer = Timer(minimum, () {
      _ready = true;
      notifyListeners();
    });
  }

  late bool _ready;
  Timer? _timer;

  bool get isReady => _ready;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class _RouteNotFound extends StatelessWidget {
  const _RouteNotFound({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: 'This page does not exist',
        message: 'We could not find "$location".',
        action: FilledButton.icon(
          onPressed: () => context.go('/dashboard'),
          icon: const Icon(Icons.dashboard_outlined),
          label: const Text('Back to the dashboard'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.brand,
            foregroundColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
