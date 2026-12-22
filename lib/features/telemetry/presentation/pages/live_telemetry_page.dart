import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/utils/formatters.dart';
import '../../../dashboard/presentation/widgets/device_selector.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';
import '../cubit/live_telemetry_cubit.dart';
import '../widgets/live_telemetry_body_3d_card.dart';
import '../widgets/live_telemetry_controls.dart';
import '../widgets/live_telemetry_session_summary.dart';
import '../widgets/live_telemetry_vitals_section.dart';
import '../widgets/live_telemetry_waveform_card.dart';
import '../widgets/telemetry_ai_section.dart';

class LiveTelemetryPage extends StatelessWidget {
  const LiveTelemetryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LiveTelemetryCubit>(
      create: (BuildContext context) => getIt<LiveTelemetryCubit>(),
      child: const _LiveTelemetryView(),
    );
  }
}

class _LiveTelemetryView extends StatefulWidget {
  const _LiveTelemetryView();

  @override
  State<_LiveTelemetryView> createState() => _LiveTelemetryViewState();
}

class _LiveTelemetryViewState extends State<_LiveTelemetryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startTelemetry();
    });
  }

  void _startTelemetry() {
    final String? deviceId = context
        .read<DevicesCubit>()
        .state
        .selectedDeviceId;
    context.read<LiveTelemetryCubit>().start(deviceId);
  }

  Future<void> _openDevicePicker() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: DeviceSelector(
              state: sheetContext.read<DevicesCubit>().state,
              onManage: () => sheetContext.push('/devices'),
            ),
          ),
        );
      },
    );
  }

  void _markEvent() {
    context.read<LiveTelemetryCubit>().markEvent();
    showAppSnackBar(
      context,
      'Event ditandai pukul ${formatClock(DateTime.now())}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(brightness),
      appBar: AppHeader(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        leading: AppHeaderIconAction(
          icon: Icons.arrow_back_ios_new_rounded,
          tooltip: 'Kembali',
          size: 40,
          iconSize: 18,
          onTap: () => context.pop(),
        ),
        title: 'Live Telemetri',
        titleStyle: context.typography.greetingTitle.copyWith(
          fontSize: 17,
          color: AppColors.primaryText(brightness),
        ),
        subtitleWidget: BlocBuilder<DevicesCubit, DevicesState>(
          builder: (BuildContext context, DevicesState state) {
            return Text(
              state.selectedDevice?.name ?? 'MediSense Smart Cuff v2',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.typography.cardSubtitle.copyWith(
                fontSize: 12,
                color: AppColors.secondaryText(brightness),
              ),
            );
          },
        ),
        actions: <Widget>[
          AppHeaderIconAction(
            icon: Icons.sensors_outlined,
            tooltip: 'Ganti perangkat',
            size: 40,
            iconSize: 18,
            onTap: _openDevicePicker,
          ),
        ],
      ),
      body: BlocListener<DevicesCubit, DevicesState>(
        listenWhen: (DevicesState previous, DevicesState current) {
          return previous.selectedDeviceId != current.selectedDeviceId;
        },
        listener: (BuildContext context, DevicesState state) =>
            _startTelemetry(),
        child: RefreshIndicator(
          onRefresh: () => context.read<LiveTelemetryCubit>().refresh(),
          child: BlocBuilder<LiveTelemetryCubit, LiveTelemetryState>(
            builder: (BuildContext context, LiveTelemetryState state) {
              final int bpm = state.measurement?.heartRate ?? 78;
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 28),
                children: <Widget>[
                  if (state.error != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: ErrorBanner(
                        message: state.error!,
                        onRetry: () =>
                            context.read<LiveTelemetryCubit>().refresh(),
                        retryLabel: 'Coba lagi',
                      ),
                    ),
                  if (state.isLoading)
                    const SizedBox(
                      height: 2,
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  LiveTelemetryBody3dCard(
                    measurement: state.measurement,
                    isLive: state.isLive,
                    isPaused: state.visualPaused,
                  ),
                  LiveTelemetryWaveformCard(samples: state.samples, bpm: bpm),
                  LiveTelemetryVitalsSection(
                    measurement: state.measurement,
                    onHeartRateDetail: () => context.push('/history'),
                    onSpo2Detail: () => context.push('/history'),
                    onTemperatureDetail: () => context.push('/history'),
                  ),
                  LiveTelemetryControls(
                    isPaused: state.visualPaused,
                    onTogglePause: () =>
                        context.read<LiveTelemetryCubit>().toggleVisualPause(),
                    onMarkEvent: _markEvent,
                  ),
                  LiveTelemetrySessionSummary(
                    duration: state.sessionDuration,
                    packetCount: state.packetCount,
                  ),
                  const SizedBox(height: 12),
                  TelemetryAiSection(measurement: state.measurement),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
