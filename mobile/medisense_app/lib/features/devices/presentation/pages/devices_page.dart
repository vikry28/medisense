import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/device.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../../../measurements/domain/measurements_repository.dart';
import '../cubit/devices_cubit.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({super.key});

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  final Map<String, Measurement?> _latestByDevice = <String, Measurement?>{};
  String _loadedSignature = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final List<Device> devices = context.read<DevicesCubit>().state.devices;
    _maybeLoadLatest(devices);
  }

  void _maybeLoadLatest(List<Device> devices) {
    final String sig = devices.map((Device d) => d.id).join(',');
    if (sig == _loadedSignature || devices.isEmpty) return;
    _loadedSignature = sig;
    if (!getIt.isRegistered<MeasurementsRepository>()) return;
    final MeasurementsRepository repo = getIt<MeasurementsRepository>();
    for (final Device device in devices) {
      unawaited(
        repo
            .latest(deviceId: device.id)
            .then((Measurement? m) {
              if (!mounted) return;
              setState(() => _latestByDevice[device.id] = m);
            })
            .catchError((_) {}),
      );
    }
  }

  Future<void> _refresh() async {
    await context.read<DevicesCubit>().refresh();
    if (!mounted) return;
    _loadedSignature = '';
    _maybeLoadLatest(context.read<DevicesCubit>().state.devices);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;

    return Scaffold(
      appBar: AppHeader(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        title: 'My Devices',
        actions: <Widget>[
          AppHeaderIconAction(
            icon: Icons.tune_rounded,
            tooltip: 'Pasangkan perangkat',
            backgroundColor: isDark
                ? const Color(0xFF1E2D3D)
                : const Color(0xFF22323A),
            iconColor: Colors.white,
            borderColor: Colors.transparent,
            onTap: () => context.push('/devices/pair'),
          ),
        ],
      ),
      body: BlocConsumer<DevicesCubit, DevicesState>(
        listener: (BuildContext context, DevicesState state) {
          _maybeLoadLatest(state.devices);
        },
        builder: (BuildContext context, DevicesState state) {
          if (state.status == DevicesStatus.loading && state.devices.isEmpty) {
            return const LoadingView(message: 'Memuat perangkat Anda…');
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: <Widget>[
                if (state.error != null) ...<Widget>[
                  ErrorBanner(
                    message: state.error!,
                    onRetry: () => context.read<DevicesCubit>().load(),
                    onDismiss: () => context.read<DevicesCubit>().clearError(),
                  ),
                  const SizedBox(height: 16),
                ],
                if (state.fromCache) ...<Widget>[
                  Text(
                    'Menampilkan perangkat tersimpan saat menghubungkan ulang…',
                    style: context.typography.meta,
                  ),
                  const SizedBox(height: 8),
                ],
                if (state.devices.isEmpty)
                  EmptyState(
                    icon: Icons.sensors_off_outlined,
                    title: 'Belum ada perangkat terpasang',
                    message: 'Masukkan kode perangkat yang ditampilkan sensor MediSense untuk mulai streaming.',
                    action: FilledButton.icon(
                      onPressed: () => context.push('/devices/pair'),
                      icon: const Icon(Icons.add_link),
                      label: const Text('Connect New Device'),
                    ),
                  )
                else ...<Widget>[
                  for (int i = 0; i < state.devices.length; i++) ...<Widget>[
                    _ShowcaseDeviceCard(
                      device: state.devices[i],
                      index: i,
                      measurement: _latestByDevice[state.devices[i].id],
                      selected: state.devices[i].id == state.selectedDeviceId,
                      onSelect: () => context.read<DevicesCubit>().select(
                        state.devices[i].id,
                      ),
                      onOpenDetail: () =>
                          context.push('/devices/${state.devices[i].id}'),
                      onConnectNewDevice: () => context.push('/devices/pair'),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ShowcaseDeviceCard extends StatelessWidget {
  const _ShowcaseDeviceCard({
    required this.device,
    required this.index,
    required this.measurement,
    required this.selected,
    required this.onSelect,
    required this.onOpenDetail,
    required this.onConnectNewDevice,
  });

  final Device device;
  final int index;
  final Measurement? measurement;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onOpenDetail;
  final VoidCallback onConnectNewDevice;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final bool isPulseVariant =
        index.isOdd ||
        device.name.toLowerCase().contains('pulse') ||
        device.name.toLowerCase().contains('cuff');

    final Color badgeColor = isPulseVariant
        ? const Color(0xFFE95D88)
        : const Color(0xFF59B5E2);
    final IconData badgeIcon = isPulseVariant
        ? Icons.monitor_heart_outlined
        : Icons.sensors_rounded;
    final String assetPath = isPulseVariant
        ? 'assets/image/device_pulse_pro.png'
        : 'assets/image/device_smart_cuff.png';

    final String spo2Text = measurement?.spo2?.toString() ?? '--';
    final String bpmText = measurement?.heartRate?.toString() ?? '--';
    final String tempText =
        measurement?.temperature?.toStringAsFixed(1) ?? '--';

    final String measuredLabel = measurement != null
        ? 'Diukur ${relativeTime(measurement!.measuredAt)}'
        : (device.lastSeenAt != null
              ? 'Terlihat ${relativeTime(device.lastSeenAt!)}'
              : 'Belum ada pengukuran');

    return Material(
      color: isDark ? const Color(0xFF131F2B) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.45)
              : AppColors.cardBorder(brightness),
          width: selected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: badgeColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                badgeIcon,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (selected)
                              const StatusPill(
                                label: 'Aktif',
                                tone: StatusTone.info,
                                dense: true,
                              )
                            else
                              StatusPill(
                                label: device.status.label,
                                tone: device.isOnline
                                    ? StatusTone.positive
                                    : StatusTone.neutral,
                                dense: true,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          device.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.cardTitle.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryText(brightness),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${device.deviceCode} · ${device.type}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.cardSubtitle.copyWith(
                            fontSize: 12.5,
                            color: AppColors.secondaryText(brightness),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Image.asset(
                    assetPath,
                    width: 86,
                    height: 82,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _DeviceMetricCol(
                      value: spo2Text,
                      unit: '%',
                      label: 'Oxygen',
                      brightness: brightness,
                    ),
                  ),
                  Expanded(
                    child: _DeviceMetricCol(
                      value: bpmText,
                      unit: 'BPM',
                      label: 'Pulse',
                      brightness: brightness,
                    ),
                  ),
                  Expanded(
                    child: _DeviceMetricCol(
                      value: tempText,
                      unit: '°C',
                      label: 'Temp',
                      brightness: brightness,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      measuredLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.meta.copyWith(
                        fontSize: 11.5,
                        color: AppColors.secondaryText(brightness),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: onOpenDetail,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF263845)
                            : const Color(0xFF22323A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              if (!device.isOnline) ...<Widget>[
                const SizedBox(height: 14),
                _ConnectNewDeviceButton(onTap: onConnectNewDevice),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceMetricCol extends StatelessWidget {
  const _DeviceMetricCol({
    required this.value,
    required this.unit,
    required this.label,
    required this.brightness,
  });

  final String value;
  final String unit;
  final String label;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Text(
              value,
              style: context.typography.metricValue.copyWith(
                fontSize: 21,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryText(brightness),
              ),
            ),
            const SizedBox(width: 3),
            Text(
              unit,
              style: context.typography.metricUnit.copyWith(
                fontSize: 11.5,
                color: AppColors.secondaryText(brightness),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: context.typography.meta.copyWith(
            fontSize: 11.5,
            color: AppColors.secondaryText(brightness),
          ),
        ),
      ],
    );
  }
}

class _ConnectNewDeviceButton extends StatelessWidget {
  const _ConnectNewDeviceButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? const Color(0xFF1E2F38) : const Color(0xFF22323A),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 54,
          alignment: Alignment.center,
          child: const Text(
            'Connect New Device',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
    );
  }
}
