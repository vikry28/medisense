import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/device.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../measurements/domain/measurements_repository.dart';
import '../cubit/devices_cubit.dart';
import '../widgets/showcase_device_card.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({super.key});

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  final Map<String, Measurement?> _latestByDevice = <String, Measurement?>{};
  String _loadedSignature = '';
  int _latestRequestGeneration = 0;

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
    final int generation = ++_latestRequestGeneration;
    for (final Device device in devices) {
      unawaited(
        repo
            .latest(deviceId: device.id)
            .then((Measurement? m) {
              if (!mounted || generation != _latestRequestGeneration) return;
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
                    ShowcaseDeviceCard(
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

