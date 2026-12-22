import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_typography.dart';

/// PPG waveform rendered with `fl_chart`.
///
/// The HTML reference draws a fixed six-pulse trace before real samples arrive;
/// [fallbackSpots] preserves that shape while live ADC samples replace it as
/// soon as the socket starts streaming.
class LiveWaveformChart extends StatelessWidget {
  const LiveWaveformChart({
    super.key,
    required this.samples,
    required this.bpm,
  });

  static const double markerX = 285;
  static const Color waveformBlue = Color(0xFF005CAB);

  static const List<FlSpot> fallbackSpots = <FlSpot>[
    FlSpot(0, 28),
    FlSpot(15, 30),
    FlSpot(25, 35),
    FlSpot(35, 58),
    FlSpot(42, 78),
    FlSpot(48, 75),
    FlSpot(55, 32),
    FlSpot(65, 26),
    FlSpot(75, 30),
    FlSpot(85, 58),
    FlSpot(92, 80),
    FlSpot(98, 76),
    FlSpot(105, 32),
    FlSpot(115, 26),
    FlSpot(125, 30),
    FlSpot(135, 58),
    FlSpot(142, 80),
    FlSpot(148, 76),
    FlSpot(155, 32),
    FlSpot(165, 26),
    FlSpot(175, 30),
    FlSpot(185, 58),
    FlSpot(192, 80),
    FlSpot(198, 76),
    FlSpot(205, 32),
    FlSpot(215, 26),
    FlSpot(225, 30),
    FlSpot(235, 58),
    FlSpot(242, 80),
    FlSpot(248, 76),
    FlSpot(255, 32),
    FlSpot(265, 26),
    FlSpot(275, 32),
    FlSpot(285, 62),
    FlSpot(290, 26),
    FlSpot(295, 28),
    FlSpot(302, 32),
    FlSpot(312, 26),
    FlSpot(322, 30),
    FlSpot(340, 45),
  ];

  final List<int> samples;
  final int bpm;

  @override
  Widget build(BuildContext context) {
    final List<FlSpot> spots = samples.isEmpty
        ? fallbackSpots
        : _spotsFromSamples(samples);
    final double markerY = _yAt(spots, markerX);

    return SizedBox(
      height: 112,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 340,
                minY: 0,
                maxY: 100,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 5,
                  getDrawingHorizontalLine: (double value) {
                    final int rounded = value.round();
                    if (rounded == 80 || rounded == 45 || rounded == 15) {
                      return const FlLine(
                        color: Color(0xFFF1F5F7),
                        strokeWidth: 1,
                        dashArray: <int>[3, 3],
                      );
                    }
                    return const FlLine(
                      color: Colors.transparent,
                      strokeWidth: 0,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                extraLinesData: ExtraLinesData(
                  verticalLines: <VerticalLine>[
                    VerticalLine(
                      x: markerX,
                      color: waveformBlue,
                      strokeWidth: 1,
                      dashArray: const <int>[2, 2],
                    ),
                  ],
                ),
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.35,
                    preventCurveOverShooting: true,
                    color: waveformBlue,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (FlSpot spot, _) =>
                          spot.x == markerX && spot.y == markerY,
                      getDotPainter:
                          (
                            FlSpot spot,
                            double percent,
                            LineChartBarData bar,
                            int index,
                          ) {
                            return FlDotCirclePainter(
                              radius: 4,
                              color: waveformBlue,
                              strokeWidth: 2,
                              strokeColor: Colors.white,
                            );
                          },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[Color(0x59005CAB), Color(0x00005CAB)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 28,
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
                    '$bpm BPM',
                    style: context.typography.badge.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(Live)',
                    style: context.typography.meta.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF34D399),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static List<FlSpot> _spotsFromSamples(List<int> raw) {
    if (raw.isEmpty) return fallbackSpots;

    const int targetPoints = 40;
    final int step = math.max(1, raw.length ~/ targetPoints);
    final List<int> sampled = <int>[];
    for (int i = 0; i < raw.length; i += step) {
      sampled.add(raw[i]);
    }
    if (sampled.length < 2) return fallbackSpots;
    if (sampled.last != raw.last) sampled.add(raw.last);

    final int min = sampled.reduce(math.min);
    final int max = sampled.reduce(math.max);
    final double range = (max - min) == 0 ? 1 : (max - min).toDouble();
    final int markerIndex = (sampled.length * markerX / 340).round().clamp(
      0,
      sampled.length - 1,
    );

    return <FlSpot>[
      for (int i = 0; i < sampled.length; i++)
        FlSpot(
          i == markerIndex ? markerX : 340 * i / (sampled.length - 1),
          18 + 64 * ((sampled[i] - min) / range),
        ),
    ];
  }

  static double _yAt(List<FlSpot> spots, double x) {
    for (final FlSpot spot in spots) {
      if (spot.x == x) return spot.y;
    }
    return 62;
  }
}
