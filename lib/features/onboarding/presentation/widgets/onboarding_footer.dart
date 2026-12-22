import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/slide_to_start_button.dart';

class OnboardingFooter extends StatelessWidget {
  const OnboardingFooter({
    super.key,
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
