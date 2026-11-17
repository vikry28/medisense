import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/parameter_style.dart';
import '../../../../core/utils/formatters.dart';
import '../cubit/history_cubit.dart';

/// Smoothed trend line for the selected measurement parameter.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.series,
    required this.parameter,
    required this.range,
  });

  final List<SeriesPoint> series;
  final MeasurementParameter parameter;
  final HistoryRange range;

  int get _decimals => parameter == MeasurementParameter.temperature ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color color = AppColors.adaptive(theme.brightness, parameter.color);

    final List<FlSpot> spots = <FlSpot>[];
    for (final SeriesPoint point in series) {
      final double? value = parameter.seriesValueOf(point);
      if (value == null) continue;
      spots.add(FlSpot(point.bucket.millisecondsSinceEpoch.toDouble(), value));
    }
    spots.sort((FlSpot a, FlSpot b) => a.x.compareTo(b.x));

    if (spots.isEmpty) return const SizedBox.shrink();

    double minX = spots.first.x;
    double maxX = spots.last.x;
    if (maxX - minX < 1000) {
      minX -= 30000;
      maxX += 30000;
    }

    double minY = spots.first.y;
    double maxY = spots.first.y;
    for (final FlSpot spot in spots) {
      if (spot.y < minY) minY = spot.y;
      if (spot.y > maxY) maxY = spot.y;
    }
    final double span = maxY - minY;
    final double padding = span == 0 ? 5 : span * 0.15;
    final double low = minY - padding;
    final double high = maxY + padding;
    final double yInterval = (high - low) / 4;
    final double xInterval = (maxX - minX) / 3;

    final TextStyle axisStyle =
        theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontSize: 10,
        ) ??
        const TextStyle(fontSize: 10);

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: low,
        maxY: high,
        clipData: const FlClipData.all(),
        lineTouchData: const LineTouchData(enabled: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval <= 0 ? 1 : yInterval,
          getDrawingHorizontalLine: (double value) {
            return FlLine(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: yInterval <= 0 ? 1 : yInterval,
              getTitlesWidget: (double value, TitleMeta meta) {
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    value.toStringAsFixed(_decimals),
                    style: axisStyle,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: xInterval <= 0 ? 1 : xInterval,
              getTitlesWidget: (double value, TitleMeta meta) {
                final DateTime date = DateTime.fromMillisecondsSinceEpoch(
                  value.round(),
                  isUtc: true,
                ).toLocal();
                final String label = range == HistoryRange.sevenDays
                    ? formatDay(date)
                    : formatClock(date);
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(label, style: axisStyle),
                );
              },
            ),
          ),
        ),
        lineBarsData: <LineChartBarData>[
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.2,
            preventCurveOverShooting: true,
            barWidth: 2.4,
            color: color,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  color.withValues(alpha: 0.3),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
