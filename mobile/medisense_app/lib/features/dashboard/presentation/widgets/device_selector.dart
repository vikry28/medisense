import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';

/// Shows the selected device and lets the user switch between paired devices.
class DeviceSelector extends StatelessWidget {
  const DeviceSelector({
    super.key,
    required this.state,
    required this.onManage,
  });

  final DevicesState state;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final device = state.selectedDevice;

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.sensors,
              color: device?.isOnline == true
                  ? AppColors.online
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  device?.name ?? 'No device selected',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        device?.deviceCode ?? 'Pair a sensor to start',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (device != null) ...<Widget>[
                      const SizedBox(width: 8),
                      StatusPill(
                        label: device.status.label,
                        tone: device.isOnline
                            ? StatusTone.positive
                            : StatusTone.neutral,
                        dense: true,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Switch device',
            onPressed: () => _openPicker(context),
            icon: const Icon(Icons.swap_horiz),
          ),
        ],
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final DevicesCubit cubit = sheetContext.read<DevicesCubit>();
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  'Select a device',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              if (state.devices.isEmpty)
                const ListTile(
                  leading: Icon(Icons.sensors_off_outlined),
                  title: Text('No paired devices'),
                ),
              for (final device in state.devices)
                ListTile(
                  leading: Icon(
                    Icons.sensors,
                    color: device.isOnline
                        ? AppColors.online
                        : Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                  ),
                  title: Text(device.name),
                  subtitle: Text(device.deviceCode),
                  trailing: device.id == state.selectedDeviceId
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    cubit.select(device.id);
                  },
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('Manage devices'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onManage();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
