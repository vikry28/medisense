import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/alert.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/realtime/realtime_service.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../../../alerts/presentation/cubit/alerts_cubit.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';
import '../cubit/dashboard_cubit.dart';
import '../widgets/device_selector.dart';
import '../widgets/ecg_waveform.dart';
import '../widgets/metric_tile.dart';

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
    await Future.wait<void>(<Future<void>>[
      dashboard.refresh(),
      alerts.syncUnreadCount(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live monitor'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Manage devices',
            onPressed: () => context.push('/devices'),
            icon: const Icon(Icons.sensors_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocListener<DevicesCubit, DevicesState>(
        listenWhen: (DevicesState previous, DevicesState current) {
          return previous.selectedDeviceId != current.selectedDeviceId;
        },
        listener: (BuildContext context, DevicesState state) {
          context.read<DashboardCubit>().start(state.selectedDeviceId);
        },
        child: BlocBuilder<DevicesCubit, DevicesState>(
          builder: (BuildContext context, DevicesState devices) {
            if (devices.status == DevicesStatus.loading &&
                devices.devices.isEmpty) {
              return const LoadingView(message: 'Loading your devices…');
            }

            if (devices.devices.isEmpty) {
              return _NoDeviceView(
                error: devices.error,
                onRetry: () => context.read<DevicesCubit>().load(),
              );
            }

            return RefreshIndicator(
              onRefresh: _refresh,
              child: BlocBuilder<DashboardCubit, DashboardState>(
                builder: (BuildContext context, DashboardState state) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: <Widget>[
                      DeviceSelector(
                        state: devices,
                        onManage: () => context.push('/devices'),
                      ),
                      const SizedBox(height: 12),
                      if (devices.error != null) ...<Widget>[
                        ErrorBanner(
                          message: devices.error!,
                          onRetry: () => context.read<DevicesCubit>().load(),
                          onDismiss: () =>
                              context.read<DevicesCubit>().clearError(),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (state.error != null) ...<Widget>[
                        ErrorBanner(message: state.error!, onRetry: _refresh),
                        const SizedBox(height: 12),
                      ],
                      if (state.fromCache) ...<Widget>[
                        InlineNotice(
                          message: state.updatedAt == null
                              ? 'Showing the last saved snapshot. Reconnecting…'
                              : 'Showing the snapshot saved ${relativeTime(state.updatedAt!)}. Reconnecting…',
                          tone: NoticeTone.info,
                          icon: Icons.cloud_off_outlined,
                        ),
                        const SizedBox(height: 12),
                      ],
                      _LiveStrip(
                        connection: state.connection,
                        updatedAt: state.updatedAt,
                      ),
                      const SizedBox(height: 14),
                      _VitalsRow(measurement: state.measurement),
                      const SizedBox(height: 16),
                      _EcgCard(state: state),
                      const SizedBox(height: 16),
                      const _AlertTeaser(),
                      const SizedBox(height: 16),
                      _MeasurementMeta(measurement: state.measurement),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NoDeviceView extends StatelessWidget {
  const _NoDeviceView({this.error, required this.onRetry});

  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        if (error != null) ...<Widget>[
          ErrorBanner(message: error!, onRetry: onRetry),
          const SizedBox(height: 20),
        ],
        EmptyState(
          icon: Icons.sensors_off_outlined,
          title: 'No device paired yet',
          message: 'Pair your MediSense sensor to stream live vitals and the ECG waveform.',
          action: FilledButton.icon(
            onPressed: () => context.push('/devices/pair'),
            icon: const Icon(Icons.add_link),
            label: const Text('Pair a device'),
          ),
        ),
      ],
    );
  }
}

class _LiveStrip extends StatelessWidget {
  const _LiveStrip({required this.connection, this.updatedAt});

  final RealtimeConnection connection;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final (String label, StatusTone tone, IconData icon) = switch (connection) {
      RealtimeConnection.connected => ('Live', StatusTone.positive, Icons.bolt),
      RealtimeConnection.connecting => (
        'Connecting',
        StatusTone.warning,
        Icons.sync,
      ),
      RealtimeConnection.disconnected => (
        'Offline',
        StatusTone.neutral,
        Icons.cloud_off_outlined,
      ),
    };

    return Row(
      children: <Widget>[
        StatusPill(label: label, tone: tone, icon: icon),
        const Spacer(),
        if (updatedAt != null)
          Text(
            'Updated ${relativeTime(updatedAt!)}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _VitalsRow extends StatelessWidget {
  const _VitalsRow({this.measurement});

  final Measurement? measurement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final MeasurementParameter parameter
            in MeasurementParameter.values) ...<Widget>[
          Expanded(
            child: MetricTile(parameter: parameter, measurement: measurement),
          ),
          if (parameter != MeasurementParameter.values.last)
            const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _EcgCard extends StatelessWidget {
  const _EcgCard({required this.state});

  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SectionCard(
      title: 'ECG waveform',
      subtitle: state.sampleRate == null
          ? 'Lead I · awaiting samples'
          : 'Lead I · ${state.sampleRate} Hz',
      trailing: state.leadOff
          ? const StatusPill(
              label: 'Lead off',
              tone: StatusTone.negative,
              icon: Icons.warning_amber_rounded,
              dense: true,
            )
          : const StatusPill(
              label: 'Lead I',
              tone: StatusTone.info,
              icon: Icons.show_chart,
              dense: true,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (state.leadOff) ...<Widget>[
            const InlineNotice(
              message: 'Electrodes are disconnected. Check the sensor pads to resume the trace.',
              tone: NoticeTone.warning,
            ),
            const SizedBox(height: 12),
          ],
          if (state.ecgGap) ...<Widget>[
            InlineNotice(
              message: 'The live trace lost continuity while the connection recovered.',
              tone: NoticeTone.info,
              action: TextButton(
                onPressed: () =>
                    context.read<DashboardCubit>().acknowledgeGap(),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Dismiss'),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (!state.ecgAvailable)
            const EmptyState(
              compact: true,
              icon: Icons.show_chart,
              title: 'Waiting for ECG data',
              message: 'The waveform appears as soon as the sensor streams its first batch.',
            )
          else
            EcgWaveform(
              samples: state.ecgSamples,
              color: AppColors.adaptive(theme.brightness, AppColors.ecg),
            ),
          if (state.ecgAvailable) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Rolling ${state.ecgSamples.length} sample window, raw ADC units.',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/history'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('History'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertTeaser extends StatelessWidget {
  const _AlertTeaser();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<AlertsCubit, AlertsState>(
      builder: (BuildContext context, AlertsState state) {
        if (state.unreadCount == 0) return const SizedBox.shrink();

        AlertModel? latest;
        for (final AlertModel alert in state.alerts) {
          if (alert.isUnread) {
            latest = alert;
            break;
          }
        }

        final String count = state.unreadCapped
            ? '${state.unreadCount}+'
            : '${state.unreadCount}';

        return SectionCard(
          onTap: () => context.go('/alerts'),
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$count unread alert${state.unreadCount == 1 ? '' : 's'}',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      latest?.message ?? 'Open the inbox to review them.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        );
      },
    );
  }
}

class _MeasurementMeta extends StatelessWidget {
  const _MeasurementMeta({this.measurement});

  final Measurement? measurement;

  @override
  Widget build(BuildContext context) {
    final Measurement? data = measurement;
    if (data == null) {
      return const SizedBox.shrink();
    }
    final ThemeData theme = Theme.of(context);

    return Row(
      children: <Widget>[
        Icon(
          Icons.schedule,
          size: 14,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Measured ${formatDateTime(data.measuredAt)} · ${data.signalQuality.label}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (data.sequence != null)
          Text(
            '#${data.sequence}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
      ],
    );
  }
}
