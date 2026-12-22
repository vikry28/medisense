import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../app_typography.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48, this.showWordmark = true});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final Widget mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.brand, Color(0xFF16B7A0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Image.asset(
        'assets/image/logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );

    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        mark,
        const SizedBox(width: 12),
        Text(
          'MediSense',
          style: context.typography.heroCardTitle.copyWith(letterSpacing: -0.6),
        ),
      ],
    );
  }
}
