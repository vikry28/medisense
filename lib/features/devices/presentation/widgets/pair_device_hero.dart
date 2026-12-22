import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';

class PairDeviceHero extends StatelessWidget {
  const PairDeviceHero({super.key, required this.brightness});

  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Center(
          child: Container(
            height: 200,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Image.asset(
              'assets/image/device_pulse_pro.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFFE95D88),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.monitor_heart_outlined,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Pulse and Oxygen Saturation',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.typography.cardSubtitle.copyWith(
                  fontSize: 13,
                  color: AppColors.secondaryText(brightness),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
