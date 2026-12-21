import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';

class AiAssistantResultSection extends StatelessWidget {
  const AiAssistantResultSection({
    super.key,
    required this.loading,
    required this.brightness,
    this.error,
    this.response,
  });

  final bool loading;
  final Brightness brightness;
  final String? error;
  final String? response;

  @override
  Widget build(BuildContext context) {
    final bool isDark = brightness == Brightness.dark;

    if (loading) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardBackground(brightness),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cardBorder(brightness)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Menganalisis data vital Anda…'),
          ],
        ),
      );
    }

    if (error != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.danger.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          error!,
          style: context.typography.cardSubtitle.copyWith(
            color: AppColors.danger,
          ),
        ),
      );
    }

    if (response != null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.cardBackground(brightness),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cardBorder(brightness)),
          boxShadow: isDark
              ? null
              : const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
        ),
        child: SelectableText(
          response!,
          style: context.typography.cardSubtitle.copyWith(
            fontSize: 13.5,
            height: 1.5,
            color: AppColors.primaryText(brightness),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
