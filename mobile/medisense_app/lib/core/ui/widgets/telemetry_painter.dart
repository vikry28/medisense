import 'package:material_ui/material_ui.dart';

class TelemetryBackdrop extends StatelessWidget {
  const TelemetryBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.4,
        child: CustomPaint(
          painter: const _TelemetryGridPainter(),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _TelemetryGridPainter extends CustomPainter {
  const _TelemetryGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = const Color(0x59C1C6D4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    final Paint dotPaint = Paint()
      ..color = const Color(0x40005CAB)
      ..style = PaintingStyle.fill;

    const double step = 32;
    for (double x = 0; x <= size.width + step; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height + step; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (double x = 0; x <= size.width + step; x += step) {
      for (double y = 0; y <= size.height + step; y += step) {
        canvas.drawCircle(Offset(x, y), 1, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
