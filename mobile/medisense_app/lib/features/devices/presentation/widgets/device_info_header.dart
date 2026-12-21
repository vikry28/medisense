import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';

class DeviceInfoHeader extends StatelessWidget {
  const DeviceInfoHeader({super.key, required this.device});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color online = AppColors.adaptive(theme.brightness, AppColors.online);

    return SectionCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: (device.isOnline ? online : theme.colorScheme.outline)
                  .withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.sensors,
              size: 28,
              color: device.isOnline
                  ? online
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  device.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  device.deviceCode,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          StatusPill(
            label: device.status.label,
            tone: device.isOnline ? StatusTone.positive : StatusTone.neutral,
            icon: device.isOnline ? Icons.bolt : Icons.cloud_off_outlined,
          ),
        ],
      ),
    );
  }
}
