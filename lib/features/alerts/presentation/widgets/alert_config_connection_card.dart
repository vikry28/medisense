import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/utils/formatters.dart';

class AlertConnectionCard extends StatelessWidget {
  const AlertConnectionCard({super.key, this.info});

  final AlertConfig? info;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Koneksi perangkat',
      subtitle: 'Dikelola otomatis oleh layanan pemantauan',
      child: Column(
        children: <Widget>[
          InfoRow(
            label: 'Peringatan offline',
            value: (info?.enabled ?? true) ? 'Aktif' : 'Nonaktif',
            icon: Icons.sensors_off_outlined,
          ),
          const SizedBox(height: 4),
          Text(
            'Peringatan koneksi perangkat dimunculkan saat sensor berhenti melapor lebih lama dari jendela pemantauan.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class AlertConfigUpdatedAt extends StatelessWidget {
  const AlertConfigUpdatedAt({super.key, required this.configs});

  final List<AlertConfig> configs;

  @override
  Widget build(BuildContext context) {
    DateTime? latest;
    for (final AlertConfig config in configs) {
      final DateTime? value = config.updatedAt;
      if (value == null) continue;
      if (latest == null || value.isAfter(latest)) latest = value;
    }
    if (latest == null) return const SizedBox.shrink();

    final ThemeData theme = Theme.of(context);
    return Center(
      child: Text(
        'Terakhir diperbarui ${formatDateTime(latest)}',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
