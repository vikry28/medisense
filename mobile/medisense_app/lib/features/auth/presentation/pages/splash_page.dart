import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/telemetry_painter.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _progress;
  late final AnimationController _halo;

  int _stepIndex = 0;
  // ignore: unused_field
  double _statusOpacity = 1;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
    )..addListener(_handleProgress);
    _halo = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _progress.forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    _halo.dispose();
    super.dispose();
  }

  void _handleProgress() {
    int next = 0;
    if (next != _stepIndex && mounted) {
      setState(() {
        _statusOpacity = 0;
        _stepIndex = next;
      });
      Future<void>.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        setState(() => _statusOpacity = 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFD),
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: TelemetryBackdrop()),
          const Positioned(
            top: -64,
            right: -64,
            child: _AmbientBlob(color: Color(0xFFBFEAE3), size: 288),
          ),
          const Positioned(
            bottom: -80,
            left: -80,
            child: _AmbientBlob(color: Color(0xFFCFE6FF), size: 320),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  _HeroSection(halo: _halo),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientBlob extends StatelessWidget {
  const _AmbientBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.35),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 90,
              spreadRadius: 30,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.halo});

  final Animation<double> halo;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 384),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _BrandLogo(halo: halo),
          const SizedBox(height: 24),
          const _BrandTypography(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.halo});

  final Animation<double> halo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 176,
      height: 176,
      child: AnimatedBuilder(
        animation: halo,
        builder: (BuildContext context, Widget? child) {
          final double scale = 0.98 + 0.04 * halo.value;
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 176,
                  height: 176,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        const Color(0xFF5EDAC8).withValues(alpha: 0.45),
                        const Color(0x662475CD),
                        const Color(0xFFB8D9FF).withValues(alpha: 0.55),
                      ],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: const Color(0x335EDAC8),
                        blurRadius: 40,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 144,
                height: 144,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFFFFFF),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x1A005CAB),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/image/logo.png',
                  width: 112,
                  height: 112,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BrandTypography extends StatelessWidget {
  const _BrandTypography();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 40,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: Color(0xFF102A43),
            ),
            children: <InlineSpan>[
              TextSpan(text: 'Medi'),
              TextSpan(
                text: 'Sense',
                style: TextStyle(
                  color: Color(0xFF008376),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(width: 24, height: 1, color: const Color(0xFFC1C6D4)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'SMART HEALTH MONITORING',
                style: TextStyle(
                  color: Color(0xFF425466),
                  fontSize: 12.8,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.6,
                ),
              ),
            ),
            Container(width: 24, height: 1, color: const Color(0xFFC1C6D4)),
          ],
        ),
      ],
    );
  }
}
