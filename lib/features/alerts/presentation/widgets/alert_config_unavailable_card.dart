import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/section_card.dart';

class AlertConfigUnavailableCard extends StatelessWidget {
  const AlertConfigUnavailableCard({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Ambang tidak tersedia', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Hubungkan kembali dan coba lagi untuk mengubah rentang peringatan Anda.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
