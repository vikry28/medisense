import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/parameter_style.dart';

/// One vital sign tile used in the dashboard grid.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.parameter,
    required this.measurement,
  });

  final MeasurementParameter parameter;
  final Measurement? measurement;

  String get _value {
    final Measurement? data = measurement;
    if (data == null) return '--';
    switch (parameter) {
      case MeasurementParameter.heartRate:
        return data.heartRate?.toString() ?? '--';
      case MeasurementParameter.spo2:
        return data.spo2?.toString() ?? '--';
      case MeasurementParameter.temperature:
        final double? value = data.temperature;
        return value == null ? '--' : value.toStringAsFixed(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = AppColors.adaptive(theme.brightness, parameter.color);

    return Container(
      height: 104,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(parameter.icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  parameter.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  _value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  parameter.unit,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
