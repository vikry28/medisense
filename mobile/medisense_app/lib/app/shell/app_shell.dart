import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/realtime/realtime_service.dart';
import '../../core/ui/widgets/floating_bottom_bar.dart';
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
        return Scaffold(
          extendBody: true,
          body: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: MediaQuery.of(context).padding
                  .copyWith(bottom: MediaQuery.of(context).padding.bottom + 76),
            ),
            child: widget.navigationShell,
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FloatingBottomBar(
                selectedIndex: widget.navigationShell.currentIndex,
                onTap: (int index) {
                  widget.navigationShell.goBranch(
                    index,
                    initialLocation:
                        index == widget.navigationShell.currentIndex,
                  );
                },
                items: <FloatingBottomBarItem>[
                  const FloatingBottomBarItem(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    tooltip: 'Home',
                  ),
                  FloatingBottomBarItem(
                    icon: Icons.monitor_heart_outlined,
                    selectedIcon: Icons.monitor_heart,
                    tooltip: 'Devices',
                  ),
                  const FloatingBottomBarItem(
                    icon: Icons.calendar_month_outlined,
                    selectedIcon: Icons.calendar_month,
                    tooltip: 'History',
                  ),
                  const FloatingBottomBarItem(
                    icon: Icons.person_outline_rounded,
                    selectedIcon: Icons.person_rounded,
                    tooltip: 'Profile',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
