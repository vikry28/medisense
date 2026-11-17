import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../cubit/devices_cubit.dart';

class DevicesPage extends StatelessWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Pair a device',
            onPressed: () => context.push('/devices/pair'),
            icon: const Icon(Icons.add_link),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<DevicesCubit, DevicesState>(
        builder: (BuildContext context, DevicesState state) {
          if (state.status == DevicesStatus.loading && state.devices.isEmpty) {
            return const LoadingView(message: 'Loading your devices…');
          }

          return RefreshIndicator(
            onRefresh: () => context.read<DevicesCubit>().refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: <Widget>[
                if (state.error != null) ...<Widget>[
                  ErrorBanner(
                    message: state.error!,
                    onRetry: () => context.read<DevicesCubit>().load(),
                    onDismiss: () => context.read<DevicesCubit>().clearError(),
                  ),
                  const SizedBox(height: 16),
                ],
                if (state.fromCache) ...<Widget>[
                  Text(
                    'Showing saved devices while reconnecting…',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (state.devices.isEmpty)
                  EmptyState(
                    icon: Icons.sensors_off_outlined,
                    title: 'No paired devices',
                    message: 'Enter the device code shown by your MediSense sensor to start streaming.',
                    action: FilledButton.icon(
                      onPressed: () => context.push('/devices/pair'),
                      icon: const Icon(Icons.add_link),
                      label: const Text('Pair a device'),
                    ),
                  )
                else
                  for (final Device device in state.devices) ...<Widget>[
                    _DeviceCard(
                      device: device,
                      selected: device.id == state.selectedDeviceId,
                      onTap: () => context.push('/devices/${device.id}'),
                      onSelect: () =>
                          context.read<DevicesCubit>().select(device.id),
                    ),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push('/devices/pair'),
                  icon: const Icon(Icons.add_link),
                  label: const Text('Pair another device'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.device,
    required this.selected,
    required this.onTap,
    required this.onSelect,
  });

  final Device device;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color online = AppColors.adaptive(theme.brightness, AppColors.online);

    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: (device.isOnline ? online : theme.colorScheme.outline)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.sensors,
              color: device.isOnline
                  ? online
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        device.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (selected) ...<Widget>[
                      const SizedBox(width: 8),
                      StatusPill(
                        label: 'Active',
                        tone: StatusTone.info,
                        dense: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  device.deviceCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    StatusPill(
                      label: device.status.label,
                      tone: device.isOnline
                          ? StatusTone.positive
                          : StatusTone.neutral,
                      dense: true,
                    ),
                    if (device.lastSeenAt != null) ...<Widget>[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Seen ${relativeTime(device.lastSeenAt!)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!selected)
            IconButton(
              tooltip: 'Use this device',
              onPressed: onSelect,
              icon: const Icon(Icons.check_circle_outline),
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.chevron_right),
            ),
        ],
      ),
    );
  }
}
