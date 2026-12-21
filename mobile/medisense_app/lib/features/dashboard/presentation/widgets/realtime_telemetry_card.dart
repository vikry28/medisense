import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/utils/formatters.dart';

class RealtimeTelemetryCard extends StatelessWidget {
  const RealtimeTelemetryCard({
    super.key,
    required this.measurement,
    required this.series,
    required this.rangeHours,
    required this.onRangeChanged,
    required this.isLive,
    required this.updatedAt,
  });

  final Measurement? measurement;
  final List<SeriesPoint> series;
  final int rangeHours;
  final ValueChanged<int> onRangeChanged;
  final bool isLive;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final int? bpm = measurement?.heartRate;
    final String time = timeLabelFor(updatedAt ?? measurement?.measuredAt);

    final List<SeriesPoint> hrPoints = series
        .where((SeriesPoint p) => p.heartRate != null)
        .toList(growable: false);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground(brightness),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.cardBorder(brightness)),
          boxShadow: isDark
              ? null
              : const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x0F172A14),
                    blurRadius: 30,
                    offset: Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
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
                          Text(
                            'Tren Telemetri Real-Time',
                            style: context.typography.sectionAction.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText(brightness),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _PulsingDot(active: isLive),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sensor MAX30102 • Stream Kontinu',
                        style: context.typography.meta.copyWith(
                          fontSize: 10,
                          color: AppColors.secondaryText(brightness),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppColors.subtleSurface(brightness),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: <Widget>[
                      for (final int h in const <int>[1, 6, 12, 24])
                        _ChartRangeChip(
                          label: '${h}H',
                          active: rangeHours == h,
                          onTap: () => onRangeChanged(h),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 112,
              child: hrPoints.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada data grafik untuk rentang ${rangeHours}J.',
                        style: context.typography.meta,
                      ),
                    )
                  : _SeriesLineChart(
                      points: hrPoints,
                      bpm: bpm,
                      time: time,
                      brightness: brightness,
                    ),
            ),
            if (hrPoints.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              _TimeAxisRow(
                points: hrPoints,
                latestTime: time,
                isLive: isLive,
                brightness: brightness,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SeriesLineChart extends StatelessWidget {
  const _SeriesLineChart({
    required this.points,
    required this.bpm,
    required this.time,
    required this.brightness,
  });

  final List<SeriesPoint> points;
  final int? bpm;
  final String time;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final List<FlSpot> spots = <FlSpot>[
      for (int i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].heartRate!),
    ];
    final double maxX = math.max(1, spots.length - 1).toDouble();
    final double minVal = spots.map((FlSpot s) => s.y).reduce(math.min);
    final double maxVal = spots.map((FlSpot s) => s.y).reduce(math.max);
    final double minY = math.max(30, minVal - 15);
    final double maxY = math.min(200, maxVal + 15);
    final FlSpot lastSpot = spots.last;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: maxX,
              minY: minY,
              maxY: maxY == minY ? minY + 20 : maxY,
              clipData: const FlClipData.all(),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: math.max(
                  10,
                  ((maxY - minY) / 3).roundToDouble(),
                ),
                getDrawingHorizontalLine: (double value) {
                  return FlLine(
                    color: brightness == Brightness.dark
                        ? Colors.white.withValues(alpha: 0.06)
                        : const Color(0xFFF1F5F7),
                    strokeWidth: 1,
                    dashArray: const <int>[3, 3],
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(show: false),
              lineTouchData: const LineTouchData(enabled: false),
              extraLinesData: ExtraLinesData(
                verticalLines: <VerticalLine>[
                  VerticalLine(
                    x: lastSpot.x,
                    color: const Color(0xFF005CAB),
                    strokeWidth: 1,
                    dashArray: const <int>[2, 2],
                  ),
                ],
              ),
              lineBarsData: <LineChartBarData>[
                LineChartBarData(
                  isCurved: spots.length > 2,
                  curveSmoothness: 0.35,
                  preventCurveOverShooting: true,
                  color: const Color(0xFF005CAB),
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (FlSpot spot, LineChartBarData bar) =>
                        spot.x == lastSpot.x && spot.y == lastSpot.y,
                    getDotPainter:
                        (
                          FlSpot spot,
                          double percent,
                          LineChartBarData bar,
                          int index,
                        ) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: const Color(0xFF005CAB),
                            strokeWidth: 2,
                            strokeColor: AppColors.cardBackground(brightness),
                          );
                        },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Color(0x47005CAB), Color(0x00005CAB)],
                    ),
                  ),
                  spots: spots,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF161E2B),
              borderRadius: BorderRadius.circular(6),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '${bpm ?? lastSpot.y.round()} BPM',
                  style: context.typography.badge.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '($time)',
                  style: context.typography.meta.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TimeAxisRow extends StatelessWidget {
  const _TimeAxisRow({
    required this.points,
    required this.latestTime,
    required this.isLive,
    required this.brightness,
  });

  final List<SeriesPoint> points;
  final String latestTime;
  final bool isLive;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final List<int> indices = <int>{
      0,
      points.length ~/ 3,
      (points.length * 2) ~/ 3,
      points.length - 1,
    }.toList()..sort();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          for (int i = 0; i < indices.length; i++)
            Text(
              i == indices.length - 1
                  ? (isLive ? '$latestTime (Live)' : latestTime)
                  : formatClock(points[indices[i]].bucket),
              style: context.typography.meta.copyWith(
                fontSize: 9,
                fontWeight: i == indices.length - 1
                    ? FontWeight.w600
                    : FontWeight.w500,
                color: i == indices.length - 1
                    ? const Color(0xFF005CAB)
                    : AppColors.secondaryText(brightness),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartRangeChip extends StatelessWidget {
  const _ChartRangeChip({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF0B1F35) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: context.typography.badge.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.secondaryText(brightness),
          ),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.active});

  final bool active;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.active
        ? const Color(0xFFF43F5E)
        : const Color(0xFF94A3B8);
    return SizedBox(
      width: 10,
      height: 10,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (widget.active)
            FadeTransition(
              opacity: Tween<double>(begin: 0.8, end: 0).animate(_controller),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1.8).animate(_controller),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}
