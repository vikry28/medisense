import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';

class AiInsightCard extends StatelessWidget {
  const AiInsightCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.content,
    this.isLoading = false,
    this.errorMessage,
    this.accentColor = const Color(0xFF0F8C7B),
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? content;
  final bool isLoading;
  final String? errorMessage;
  final Color accentColor;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(brightness),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder(brightness)),
        boxShadow: brightness == Brightness.light
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: context.typography.sectionTitle.copyWith(
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText(brightness),
                      ),
                    ),
                  ],
                ),
              ),
              if (primaryActionLabel != null && onPrimaryAction != null)
                TextButton(
                  onPressed: isLoading ? null : onPrimaryAction,
                  child: Text(primaryActionLabel!),
                ),
            ],
          ),
          if (isLoading) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.subtleSurface(brightness),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Menganalisis data tanda vital dengan AI...',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText(brightness),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (errorMessage != null) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Text(
                errorMessage!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: const Color(0xFFB91C1C)),
              ),
            ),
          ] else if (content != null && content!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.subtleSurface(brightness),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder(brightness)),
              ),
              child: Text(
                content!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primaryText(brightness),
                  height: 1.45,
                ),
              ),
            ),
          ],
          if (secondaryActionLabel != null &&
              onSecondaryAction != null) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: isLoading ? null : onSecondaryAction,
                icon: const Icon(Icons.copy_all_outlined, size: 16),
                label: Text(secondaryActionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
