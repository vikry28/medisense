import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF102A43),
            Color(0xFF102A43),
            Color(0xFF2878D0),
          ],
          stops: <double>[0, 0.55, 1],
        ),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: <Widget>[
          const Positioned.fill(
            child: IgnorePointer(
              child: Opacity(opacity: 0.2, child: _BiosensorWave()),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, topInset + 12, 24, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 80,
                  height: 80,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .3),
                    ),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/image/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selamat Datang Kembali',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 290),
                  child: const Text(
                    'Masuk untuk memantau tanda vital dan telemetri biosensor Anda secara real-time.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xE6E0F2FE),
                      fontSize: 12,
                      height: 1.6,
                      fontWeight: FontWeight.w400,
                    ),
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

class _BiosensorWave extends StatelessWidget {
  const _BiosensorWave();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _BiosensorWavePainter(),
      size: Size.infinite,
    );
  }
}

class _BiosensorWavePainter extends CustomPainter {
  const _BiosensorWavePainter();

  static const List<Offset> _points = <Offset>[
    Offset(-20, 130),
    Offset(70, 130),
    Offset(85, 95),
    Offset(105, 175),
    Offset(125, 60),
    Offset(145, 150),
    Offset(160, 130),
    Offset(420, 130),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / 400;
    final double scaleY = size.height / 240;

    final Path path = Path();
    for (int index = 0; index < _points.length; index++) {
      final Offset point = _points[index];
      final Offset scaled = Offset(point.dx * scaleX, point.dy * scaleY);
      if (index == 0) {
        path.moveTo(scaled.dx, scaled.dy);
      } else {
        path.lineTo(scaled.dx, scaled.dy);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF18A999)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    _drawGlow(
      canvas,
      Offset(30 * scaleX, 50 * scaleY),
      50 * math.min(scaleX, scaleY),
      const Color(0xFF2878D0),
      24 * math.min(scaleX, scaleY),
    );
    _drawGlow(
      canvas,
      Offset(370 * scaleX, 60 * scaleY),
      60 * math.min(scaleX, scaleY),
      const Color(0xFF18A999),
      30 * math.min(scaleX, scaleY),
    );
  }

  void _drawGlow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double blur,
  ) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.4)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  @override
  bool shouldRepaint(covariant _BiosensorWavePainter oldDelegate) => false;
}
