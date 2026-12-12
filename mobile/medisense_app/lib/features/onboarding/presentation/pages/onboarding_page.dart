import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/onboarding_gate.dart';
import '../../../../core/ui/widgets/slide_to_start_button.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.gate, this.onFinished});

  final OnboardingGate gate;

  final VoidCallback? onFinished;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const List<_OnboardingSlide> _slides = <_OnboardingSlide>[
    _OnboardingSlide(
      image: 'assets/image/onboarding1.png',
      title: 'Kesehatan Anda,\nPrioritas Utama Kami',
      subtitle:
          'Pantau tanda vital, ritme jantung, dan saturasi oksigen real-time '
          'langsung dari biosensor IoT cerdas.',
    ),
    _OnboardingSlide(
      image: 'assets/image/onboarding2.png',
      title: 'Semua Data Vital,\nDalam Satu Layar',
      subtitle:
          'Lihat denyut jantung, SpO2, suhu tubuh, dan ritme ECG dari perangkat '
          'Anda kapan saja.',
    ),
    _OnboardingSlide(
      image: 'assets/image/onboarding3.png',
      title: 'Peringatan Dini,\nTenang Sepanjang Hari',
      subtitle:
          'Terima notifikasi saat nilai vital melewati batas yang Anda atur '
          'sendiri.',
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handlePageChange);
  }

  @override
  void dispose() {
    _controller.removeListener(_handlePageChange);
    _controller.dispose();
    super.dispose();
  }

  void _handlePageChange() {
    final int index = _controller.page?.round() ?? 0;
    if (index != _index && mounted) setState(() => _index = index);
  }

  Future<void> _finish() async {
    await widget.gate.complete();
    widget.onFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        itemCount: _slides.length,
        itemBuilder: (BuildContext context, int index) {
          return _OnboardingSlideView(
            slide: _slides[index],
            activeIndex: _index,
            currentIndex: index,
            count: _slides.length,
            onSkip: _finish,
            onStart: _finish,
            onLogin: _finish,
          );
        },
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  final String image;
  final String title;
  final String subtitle;
}

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({
    required this.slide,
    required this.activeIndex,
    required this.currentIndex,
    required this.count,
    required this.onSkip,
    required this.onStart,
    required this.onLogin,
  });

  final _OnboardingSlide slide;
  final int activeIndex;
  final int currentIndex;
  final int count;
  final Future<void> Function() onSkip;
  final Future<void> Function() onStart;
  final Future<void> Function() onLogin;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final List<Shadow> shadows = const <Shadow>[
      Shadow(offset: Offset(0, 1), blurRadius: 3, color: Color(0x66000000)),
    ];

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(slide.image, fit: BoxFit.cover),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: size.height * 0.6,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0xE6258DE8),
                    Color(0x73258DE8),
                    Colors.transparent,
                  ],
                  stops: <double>[0, 0.5, 1],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: size.height * 0.33,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: <Color>[
                    Color(0xB3020617),
                    Color(0x4D0F172A),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _BrandBar(onSkip: onSkip, shadows: shadows),
                const SizedBox(height: 20),
                Text(
                  slide.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                    shadows: shadows,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(
                    slide.subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                      shadows: shadows,
                    ),
                  ),
                ),
                const Spacer(),
                _Footer(
                  activeIndex: activeIndex,
                  currentIndex: currentIndex,
                  count: count,
                  onStart: onStart,
                  onLogin: onLogin,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandBar extends StatelessWidget {
  const _BrandBar({required this.onSkip, required this.shadows});

  final Future<void> Function() onSkip;
  final List<Shadow> shadows;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Image.asset('assets/image/logo.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: 10),
            Text(
              'MediSense',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                shadows: shadows,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () => unawaited(onSkip()),
          style: TextButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('Lewati'),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.activeIndex,
    required this.currentIndex,
    required this.count,
    required this.onStart,
    required this.onLogin,
  });

  final int activeIndex;
  final int currentIndex;
  final int count;
  final Future<void> Function() onStart;
  final Future<void> Function() onLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int index = 0; index < count; index++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: activeIndex == index ? 24 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: activeIndex == index
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SlideToStartButton(
          key: ValueKey<int>(currentIndex),
          onCompleted: () => unawaited(onStart()),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => unawaited(onLogin()),
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              children: const <TextSpan>[
                TextSpan(text: 'Sudah punya akun? '),
                TextSpan(
                  text: 'Masuk di sini',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationThickness: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: 128,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}
