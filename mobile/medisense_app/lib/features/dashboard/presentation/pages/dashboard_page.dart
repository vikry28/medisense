import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/models/user.dart';
import '../../../../core/service/realtime_service.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../alerts/presentation/cubit/alerts_cubit.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';
import '../cubit/dashboard_cubit.dart';
import '../widgets/dashboard_ai_insights_section.dart';
import '../widgets/dashboard_metric_filter.dart';
import '../widgets/dashboard_vitals_section.dart';
import '../widgets/doctor_device_card.dart';
import '../widgets/live_monitoring_button.dart';
import '../widgets/realtime_telemetry_card.dart';
import '../widgets/recent_measurements_section.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DashboardCubit>(
      create: (BuildContext context) => getIt<DashboardCubit>(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  int _selectedMetric = 0;

  static const List<String> _metrics = <String>[
    'Semua Metrik',
    'Detak Jantung',
    'SpO2 Oksigen',
    'Suhu Tubuh',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final String? deviceId = context
          .read<DevicesCubit>()
          .state
          .selectedDeviceId;
      context.read<DashboardCubit>().start(deviceId);
    });
  }

  Future<void> _refresh() async {
    final DashboardCubit dashboard = context.read<DashboardCubit>();
    final AlertsCubit alerts = context.read<AlertsCubit>();
    try {
      await Future.wait<void>(<Future<void>>[
        dashboard.refresh(),
        alerts.syncUnreadCount(),
        context.read<DevicesCubit>().load(),
      ]);
    } on Object {
      // Child cubits report their own errors through state.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;
    return BlocListener<DevicesCubit, DevicesState>(
      listenWhen: (DevicesState previous, DevicesState current) {
        return previous.selectedDeviceId != current.selectedDeviceId;
      },
      listener: (BuildContext context, DevicesState state) {
        context.read<DashboardCubit>().start(state.selectedDeviceId);
      },
      child: ColoredBox(
        color: AppColors.scaffoldBackground(Theme.of(context).brightness),
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (BuildContext context, AuthState auth) {
              return BlocBuilder<AlertsCubit, AlertsState>(
                buildWhen: (AlertsState p, AlertsState c) =>
                    p.unreadCount != c.unreadCount,
                builder: (BuildContext context, AlertsState alerts) {
                  return BlocBuilder<DashboardCubit, DashboardState>(
                    builder: (BuildContext context, DashboardState dashboard) {
                      final User? user = auth.user;
                      final Measurement? m = dashboard.measurement;
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 28),
                        children: <Widget>[
                          AppHeader(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            leading: AppHeaderAvatar(
                              size: 44,
                              borderRadius: 14,
                              imageUrl: 'assets/image/doctor_webb_crop.png',
                              fallbackText: user?.initials ?? 'R',
                            ),
                            titleWidget: Text.rich(
                              TextSpan(
                                children: <InlineSpan>[
                                  user?.name != null
                                      ? TextSpan(text: 'Halo, ${user?.name} ')
                                      : const TextSpan(text: 'Halo, Pengguna '),
                                  TextSpan(
                                    text: '👋',
                                    style: context.typography.greetingTitle
                                        .copyWith(fontSize: 16, height: 1.2),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.typography.greetingTitle.copyWith(
                                color: AppColors.primaryText(
                                  Theme.of(context).brightness,
                                ),
                                height: 1.2,
                              ),
                            ),
                            subtitle: user?.name != null
                                ? '${user?.name} • ${user?.role ?? 'Pasien'}'
                                : 'Pasien MediSense',
                            actions: <Widget>[
                              AppHeaderIconAction(
                                icon: Icons.search,
                                onTap: () => context.push('/search'),
                                tooltip: 'Pencarian',
                                backgroundColor: isDark
                                    ? const Color(0xFF1E2D3D)
                                    : const Color(0xFF22323A),
                                iconColor: Colors.white,
                              ),
                              AppHeaderIconAction(
                                icon: Icons.notifications_outlined,
                                onTap: () => context.push('/alerts'),
                                tooltip: 'Notifikasi kesehatan',
                                showDot: alerts.unreadCount > 0,
                                backgroundColor: isDark
                                    ? const Color(0xFF1E2D3D)
                                    : const Color(0xFF22323A),
                                iconColor: Colors.white,
                              ),
                            ],
                          ),
                          if (dashboard.error != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                              child: ErrorBanner(
                                message: dashboard.error!,
                                onRetry: _refresh,
                              ),
                            ),
                          if (dashboard.fromCache)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                              child: InlineNotice(
                                message: dashboard.updatedAt == null
                                    ? 'Menampilkan snapshot tersimpan. Menghubungkan ulang…'
                                    : 'Menampilkan snapshot tersimpan. Menghubungkan ulang…',
                                icon: Icons.cloud_off_outlined,
                              ),
                            ),
                          const DoctorDeviceCard(),
                          DashboardMetricFilter(
                            metrics: _metrics,
                            selected: _selectedMetric,
                            onSelected: (int i) =>
                                setState(() => _selectedMetric = i),
                          ),
                          DashboardVitalsSection(
                            selectedMetric: _selectedMetric,
                            measurement: m,
                            updatedAt: dashboard.updatedAt,
                          ),
                          RealtimeTelemetryCard(
                            measurement: m,
                            series: dashboard.series,
                            rangeHours: dashboard.rangeHours,
                            onRangeChanged: (int hours) =>
                                context.read<DashboardCubit>().setRange(hours),
                            isLive:
                                dashboard.connection ==
                                RealtimeConnection.connected,
                            updatedAt: dashboard.updatedAt,
                          ),
                          const SizedBox(height: 15),
                          LiveMonitoringButton(
                            onPressed: () =>
                                context.push('/dashboard/telemetry'),
                          ),
                          const SizedBox(height: 15),
                          DashboardAiInsightsSection(
                            latest: m,
                            series: dashboard.series,
                            unreadAlerts: context
                                .watch<AlertsCubit>()
                                .state
                                .unreadCount,
                          ),
                          RecentMeasurementsSection(
                            measurements: dashboard.recentMeasurements,
                            deviceCode: context
                                .read<DevicesCubit>()
                                .state
                                .selectedDevice
                                ?.deviceCode,
                            onViewAll: () => context.go('/history'),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

