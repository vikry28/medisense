import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';

/// Rolling ECG trace rendered with a custom painter.
///
/// The live dashboard keeps about six seconds of raw 12-bit samples, so the
/// painter normalises the current window instead of assuming an absolute ADC
/// baseline. This keeps the waveform visible while the electrodes settle.
class EcgWaveform extends StatelessWidget {
  const EcgWaveform({
    super.key,
    required this.samples,
    this.height = 172,
    this.color = AppColors.ecg,
    this.drawGrid = true,
  });

  final List<int> samples;
  final double height;
  final Color color;
  final bool drawGrid;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Semantics(
      label: 'ECG waveform',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _EcgPainter(
            samples: samples,
            color: AppColors.adaptive(theme.brightness, color),
            gridColor: theme.colorScheme.outlineVariant,
            drawGrid: drawGrid,
          ),
        ),
      ),
    );
  }
}

class _EcgPainter extends CustomPainter {
  _EcgPainter({
    required this.samples,
    required this.color,
    required this.gridColor,
    required this.drawGrid,
  });

  final List<int> samples;
  final Color color;
  final Color gridColor;
  final bool drawGrid;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    if (drawGrid) {
      final Paint grid = Paint()
        ..color = gridColor.withValues(alpha: 0.45)
        ..strokeWidth = 1;
      const int columns = 10;
      const int rows = 6;
      for (int i = 1; i < columns; i++) {
        final double x = size.width * i / columns;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      }
      for (int i = 1; i < rows; i++) {
        final double y = size.height * i / rows;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
      }
    }

    if (samples.length < 2) {
      final Paint idle = Paint()
        ..color = gridColor
        ..strokeWidth = 1.4;
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        idle,
      );
      return;
    }

    int min = samples.first;
    int max = samples.first;
    for (final int value in samples) {
      if (value < min) min = value;
      if (value > max) max = value;
    }

    // Guard against amplifying ADC noise when the trace is almost flat.
    if (max - min < 160) {
      final int mid = (max + min) ~/ 2;
      min = mid - 80;
      max = mid + 80;
    } else {
      final int pad = math.max(20, ((max - min) * 0.08).round());
      min -= pad;
      max += pad;
    }

    const double verticalPadding = 10;
    final double usableHeight = size.height - verticalPadding * 2;
    final double span = (max - min).toDouble();
    final double stepX = size.width / (samples.length - 1);

    final Path path = Path();
    for (int i = 0; i < samples.length; i++) {
      final double x = stepX * i;
      final double normalised = (samples[i] - min) / span;
      final double y = verticalPadding + (1 - normalised) * usableHeight;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final Paint glow = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final Paint trace = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, glow);
    canvas.drawPath(path, trace);
  }

  @override
  bool shouldRepaint(_EcgPainter oldDelegate) {
    return !identical(oldDelegate.samples, samples) ||
        oldDelegate.color != color ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.drawGrid != drawGrid;
  }
}
