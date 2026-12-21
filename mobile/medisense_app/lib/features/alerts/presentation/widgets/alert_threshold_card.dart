import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/parameter_style.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../cubit/alert_config_cubit.dart';

class AlertThresholdCard extends StatelessWidget {
  const AlertThresholdCard({
    super.key,
    required this.parameter,
    required this.config,
  });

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
          'Parameter ini belum dikonfigurasi di server.',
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
              current.enabled ? 'Peringatan aktif' : 'Peringatan dijeda',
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
        hint: 'Rentang istirahat normal sekitar 60–100 bpm.',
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
        hint: 'Peringatan di bawah 90 % umum untuk orang dewasa.',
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
        hint: 'Suhu tubuh normal sekitar 36,5–37,5 °C.',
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
