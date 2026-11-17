import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/realtime/realtime_service.dart';
import '../../features/alerts/presentation/cubit/alerts_cubit.dart';
import '../../features/devices/presentation/cubit/devices_cubit.dart';
import '../di/service_locator.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _bootstrap();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    unawaited(getIt<RealtimeService>().connect());
    unawaited(context.read<AlertsCubit>().syncUnreadCount());
  }

  void _bootstrap() {
    final RealtimeService realtime = getIt<RealtimeService>();
    unawaited(realtime.connect());

    final DevicesCubit devices = context.read<DevicesCubit>();
    if (devices.state.status == DevicesStatus.initial) {
      unawaited(devices.load());
    }

    final AlertsCubit alerts = context.read<AlertsCubit>();
    if (alerts.state.status == AlertsStatus.initial) {
      unawaited(alerts.load());
    }
    unawaited(alerts.syncUnreadCount());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlertsCubit, AlertsState>(
      buildWhen: (AlertsState previous, AlertsState current) {
        return previous.unreadCount != current.unreadCount ||
            previous.unreadCapped != current.unreadCapped;
      },
      builder: (BuildContext context, AlertsState alerts) {
        final String badge = alerts.unreadCapped
            ? '50+'
            : '${alerts.unreadCount}';

        return Scaffold(
          body: widget.navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: widget.navigationShell.currentIndex,
            onDestinationSelected: (int index) {
              widget.navigationShell.goBranch(
                index,
                initialLocation: index == widget.navigationShell.currentIndex,
              );
            },
            destinations: <Widget>[
              const NavigationDestination(
                icon: Icon(Icons.monitor_heart_outlined),
                selectedIcon: Icon(Icons.monitor_heart),
                label: 'Live',
              ),
              const NavigationDestination(
                icon: Icon(Icons.timeline_outlined),
                selectedIcon: Icon(Icons.timeline),
                label: 'History',
              ),
              NavigationDestination(
                icon: _AlertIcon(
                  count: badge,
                  visible: alerts.unreadCount > 0,
                  icon: Icons.notifications_outlined,
                ),
                selectedIcon: _AlertIcon(
                  count: badge,
                  visible: alerts.unreadCount > 0,
                  icon: Icons.notifications,
                ),
                label: 'Alerts',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AlertIcon extends StatelessWidget {
  const _AlertIcon({
    required this.count,
    required this.visible,
    required this.icon,
  });

  final String count;
  final bool visible;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: visible,
      label: Text(count),
      child: Icon(icon),
    );
  }
}
