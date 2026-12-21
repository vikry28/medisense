import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';

class AiQuickTopicsCard extends StatelessWidget {
  const AiQuickTopicsCard({
    super.key,
    required this.loading,
    required this.onSummarize,
    required this.onAsk,
  });

  final bool loading;
  final VoidCallback onSummarize;
  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Topik Cepat', style: context.typography.sectionTitle),
          const SizedBox(height: 4),
          Text(
            'Pilih pertanyaan cepat atau tulis pertanyaan Anda di bawah.',
            style: context.typography.cardSubtitle,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ActionChip(
                label: const Text('Ringkas kondisi saya'),
                onPressed: loading ? null : onSummarize,
              ),
              ActionChip(
                label: const Text('Apakah detak jantung normal?'),
                onPressed: loading
                    ? null
                    : () => onAsk(
                        'Apakah detak jantung saya saat ini normal?',
                      ),
              ),
              ActionChip(
                label: const Text('Tips menjaga SpO2'),
                onPressed: loading
                    ? null
                    : () => onAsk(
                        'Bagaimana cara menjaga saturasi oksigen tetap optimal?',
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
