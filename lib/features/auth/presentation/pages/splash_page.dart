import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/telemetry_painter.dart';
import '../widgets/splash_hero.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _halo;

  @override
  void initState() {
    super.initState();
    _halo = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _halo.dispose();
    super.dispose();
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
            child: SplashAmbientBlob(color: Color(0xFFBFEAE3), size: 288),
          ),
          const Positioned(
            bottom: -80,
            left: -80,
            child: SplashAmbientBlob(color: Color(0xFFCFE6FF), size: 320),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  SplashHeroSection(halo: _halo),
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
