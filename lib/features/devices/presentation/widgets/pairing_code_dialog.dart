import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/devices_repository.dart';

Future<void> showPairingCodeDialog(BuildContext context, PairingCode code) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Kode pemasangan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Masukkan kode ini pada perangkat untuk menautkannya kembali. Kode kedaluwarsa pukul '
              '${formatClock(code.expiresAt)}.',
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            SelectableText(
              code.code,
              style: Theme.of(dialogContext).textTheme.headlineMedium
                  ?.copyWith(letterSpacing: 6, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code.code));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            icon: const Icon(Icons.copy_all_outlined),
            label: const Text('Salin'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Selesai'),
          ),
        ],
      );
    },
  );
}
