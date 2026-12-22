import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';

class ActiveDeviceNotice extends StatelessWidget {
  const ActiveDeviceNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: AppRadii.controlBorder,
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.check_circle, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ini adalah perangkat yang ditampilkan di dasbor langsung.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
