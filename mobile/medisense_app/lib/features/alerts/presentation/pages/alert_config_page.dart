import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/alert.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/parameter_style.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/utils/formatters.dart';
import '../cubit/alert_config_cubit.dart';

class AlertConfigPage extends StatelessWidget {
  const AlertConfigPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AlertConfigCubit>(
      create: (BuildContext context) => getIt<AlertConfigCubit>(),
      child: const _AlertConfigView(),
    );
  }
}

class _AlertConfigView extends StatefulWidget {
  const _AlertConfigView();

  @override
  State<_AlertConfigView> createState() => _AlertConfigViewState();
}

class _AlertConfigViewState extends State<_AlertConfigView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AlertConfigCubit>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AlertConfigCubit, AlertConfigState>(
      listenWhen: (AlertConfigState previous, AlertConfigState current) {
        return current.info != null && current.info != previous.info;
      },
      listener: (BuildContext context, AlertConfigState state) {
        if (state.info == null) return;
        showAppSnackBar(context, state.info!);
        context.read<AlertConfigCubit>().clearFeedback();
      },
      builder: (BuildContext context, AlertConfigState state) {
        final ThemeData theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Alert thresholds'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Reload',
                onPressed: state.saving
                    ? null
                    : () => context.read<AlertConfigCubit>().load(),
                icon: const Icon(Icons.refresh),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: state.isLoading && !state.isReady
              ? const LoadingView(message: 'Loading thresholds…')
              : RefreshIndicator(
                  onRefresh: () => context.read<AlertConfigCubit>().load(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: <Widget>[
                      const InlineNotice(
                        message: 'Each vital is checked against its range after every reading. Disable a parameter to stop its alerts without deleting the bounds.',
                        tone: NoticeTone.info,
                        icon: Icons.notifications_active_outlined,
                      ),
                      const SizedBox(height: 16),
                      if (state.error != null) ...<Widget>[
                        ErrorBanner(
                          message: state.error!,
                          onDismiss: () =>
                              context.read<AlertConfigCubit>().clearFeedback(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (!state.isReady)
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                'Thresholds are unavailable',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Reconnect and try again to edit your alert ranges.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    context.read<AlertConfigCubit>().load(),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Try again'),
                              ),
                            ],
                          ),
                        )
                      else ...<Widget>[
                        for (final AlertParameter parameter
                            in AlertParameter.values.where(
                              (AlertParameter parameter) =>
                                  parameter.isConfigurable,
                            )) ...<Widget>[
                          _ThresholdCard(
                            parameter: parameter,
                            config: state.configFor(parameter),
                          ),
                          const SizedBox(height: 12),
                        ],
                        _ConnectionCard(
                          info: state.configFor(
                            AlertParameter.deviceConnection,
                          ),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Save thresholds',
                          icon: Icons.save_outlined,
                          loading: state.saving,
                          onPressed: () =>
                              context.read<AlertConfigCubit>().save(),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: state.saving
                              ? null
                              : () => context.read<AlertConfigCubit>().reset(),
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Reset changes'),
                        ),
                        if (state.configs.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 14),
                          _UpdatedAt(configs: state.configs),
                        ],
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _RangeSpec {
  const _RangeSpec({
    required this.min,
    required this.max,
    required this.step,
    required this.defaultLow,
    required this.defaultHigh,
    required this.decimals,
    required this.unit,
    required this.hint,
  });

  final double min;
  final double max;
  final double step;
  final double defaultLow;
  final double defaultHigh;
  final int decimals;
  final String unit;
  final String hint;

  double snap(double value) {
    final double snapped = (value / step).round() * step;
    final double clamped = snapped.clamp(min, max);
    return double.parse(clamped.toStringAsFixed(decimals));
  }
}

_RangeSpec _specFor(AlertParameter parameter) {
  switch (parameter) {
    case AlertParameter.heartRate:
      return const _RangeSpec(
        min: 20,
        max: 220,
        step: 1,
        defaultLow: 50,
        defaultHigh: 120,
        decimals: 0,
        unit: 'bpm',
        hint: 'Typical resting range is 60–100 bpm.',
      );
    case AlertParameter.spo2:
      return const _RangeSpec(
        min: 50,
        max: 100,
        step: 1,
        defaultLow: 90,
        defaultHigh: 100,
        decimals: 0,
        unit: '%',
        hint: 'Alerting below 90 % is common for adults.',
      );
    case AlertParameter.temperature:
      return const _RangeSpec(
        min: 30,
        max: 45,
        step: 0.1,
        defaultLow: 36,
        defaultHigh: 38,
        decimals: 1,
        unit: '°C',
        hint: 'A normal body temperature is about 36.5–37.5 °C.',
      );
    case AlertParameter.deviceConnection:
      return const _RangeSpec(
        min: 0,
        max: 1,
        step: 1,
        defaultLow: 0,
        defaultHigh: 1,
        decimals: 0,
        unit: '',
        hint: '',
      );
  }
}

class _ThresholdCard extends StatelessWidget {
  const _ThresholdCard({required this.parameter, required this.config});

  final AlertParameter parameter;
  final AlertConfig? config;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AlertConfig? current = config;
    final Color color = AppColors.adaptive(theme.brightness, parameter.color);

    if (current == null) {
      return SectionCard(
        title: parameter.label,
        child: Text(
          'This parameter is not configured on the server yet.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final _RangeSpec spec = _specFor(parameter);
    final double low = spec.snap(
      (current.minValue ?? spec.defaultLow)
          .clamp(spec.min, spec.max)
          .toDouble(),
    );
    final double high = spec.snap(
      (current.maxValue ?? spec.defaultHigh).clamp(low, spec.max).toDouble(),
    );

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SwitchListTile.adaptive(
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            value: current.enabled,
            onChanged: (bool value) =>
                context.read<AlertConfigCubit>().setEnabled(parameter, value),
            secondary: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(parameter.icon, size: 19, color: color),
            ),
            title: Text(parameter.label, style: theme.textTheme.titleSmall),
            subtitle: Text(
              current.enabled ? 'Alerts are active' : 'Alerts are paused',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: <Widget>[
                _BoundChip(
                  label: 'Min',
                  value: low,
                  suffix: spec.unit,
                  decimals: spec.decimals,
                  disabled: !current.enabled,
                ),
                const SizedBox(width: 8),
                _BoundChip(
                  label: 'Max',
                  value: high,
                  suffix: spec.unit,
                  decimals: spec.decimals,
                  disabled: !current.enabled,
                ),
                const Spacer(),
                Text(
                  spec.hint,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          RangeSlider(
            values: RangeValues(low, high),
            min: spec.min,
            max: spec.max,
            divisions: ((spec.max - spec.min) / spec.step).round(),
            labels: RangeLabels(
              low.toStringAsFixed(spec.decimals),
              high.toStringAsFixed(spec.decimals),
            ),
            onChanged: current.enabled
                ? (RangeValues values) {
                    final AlertConfigCubit cubit = context
                        .read<AlertConfigCubit>();
                    cubit.setMinValue(parameter, spec.snap(values.start));
                    cubit.setMaxValue(parameter, spec.snap(values.end));
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class _BoundChip extends StatelessWidget {
  const _BoundChip({
    required this.label,
    required this.value,
    required this.suffix,
    required this.decimals,
    required this.disabled,
  });

  final String label;
  final double value;
  final String suffix;
  final int decimals;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = disabled
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        '$label ${value.toStringAsFixed(decimals)} $suffix',
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({this.info});

  final AlertConfig? info;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Device connection',
      subtitle: 'Managed automatically by the monitoring service',
      child: Column(
        children: <Widget>[
          InfoRow(
            label: 'Offline alerts',
            value: (info?.enabled ?? true) ? 'Enabled' : 'Disabled',
            icon: Icons.sensors_off_outlined,
          ),
          const SizedBox(height: 4),
          Text(
            'A device connection alert is raised when the sensor stops reporting for longer than the monitoring window.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpdatedAt extends StatelessWidget {
  const _UpdatedAt({required this.configs});

  final List<AlertConfig> configs;

  @override
  Widget build(BuildContext context) {
    DateTime? latest;
    for (final AlertConfig config in configs) {
      final DateTime? value = config.updatedAt;
      if (value == null) continue;
      if (latest == null || value.isAfter(latest)) latest = value;
    }
    if (latest == null) return const SizedBox.shrink();

    final ThemeData theme = Theme.of(context);
    return Center(
      child: Text(
        'Last updated ${formatDateTime(latest)}',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
