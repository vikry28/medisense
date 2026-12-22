import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/section_card.dart';

class DeviceManagementCard extends StatelessWidget {
  const DeviceManagementCard({
    super.key,
    required this.mutating,
    required this.onRename,
    required this.onGeneratePairingCode,
    required this.onUnpair,
  });

  final bool mutating;
  final VoidCallback onRename;
  final VoidCallback onGeneratePairingCode;
  final VoidCallback onUnpair;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Manajemen',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OutlinedButton.icon(
            onPressed: mutating ? null : onRename,
            icon: const Icon(Icons.drive_file_rename_outline),
            label: const Text('Ganti nama perangkat'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: mutating ? null : onGeneratePairingCode,
            icon: const Icon(Icons.key_outlined),
            label: const Text('Buat kode pemasangan'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: mutating ? null : onUnpair,
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            icon: const Icon(Icons.link_off),
            label: const Text('Lepas perangkat'),
          ),
        ],
      ),
    );
  }
}
