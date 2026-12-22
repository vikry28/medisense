import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/onboarding_gate.dart';
import '../widgets/onboarding_slide.dart';
import '../widgets/onboarding_slide_view.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.gate, this.onFinished});

  final OnboardingGate gate;
  final VoidCallback? onFinished;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;
  bool _finishing = false;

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
    if (!mounted || !_controller.hasClients) return;
    final double? page = _controller.page;
    if (page == null) return;
    final int index = page.round();
    if (index != _index) setState(() => _index = index);
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    try {
      await widget.gate.complete();
    } finally {
      _finishing = false;
    }
    if (!mounted) return;
    widget.onFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        itemCount: onboardingSlides.length,
        itemBuilder: (BuildContext context, int index) {
          return OnboardingSlideView(
            slide: onboardingSlides[index],
            activeIndex: _index,
            currentIndex: index,
            count: onboardingSlides.length,
            onSkip: _finish,
            onStart: _finish,
            onLogin: _finish,
          );
        },
      ),
    );
  }
}
