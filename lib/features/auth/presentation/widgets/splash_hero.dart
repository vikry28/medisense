import 'package:material_ui/material_ui.dart';

class SplashAmbientBlob extends StatelessWidget {
  const SplashAmbientBlob({super.key, required this.color, required this.size});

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

class SplashHeroSection extends StatelessWidget {
  const SplashHeroSection({super.key, required this.halo});

  final Animation<double> halo;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 384),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SplashBrandLogo(halo: halo),
          const SizedBox(height: 24),
          const SplashBrandTypography(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class SplashBrandLogo extends StatelessWidget {
  const SplashBrandLogo({super.key, required this.halo});

  final Animation<double> halo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 176,
      height: 176,
      child: AnimatedBuilder(
        animation: halo,
        builder: (BuildContext context, Widget? child) {
          return Image.asset(
            'assets/image/logo.png',
            width: 112,
            height: 112,
            fit: BoxFit.contain,
          );
        },
      ),
    );
  }
}

class SplashBrandTypography extends StatelessWidget {
  const SplashBrandTypography({super.key});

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
