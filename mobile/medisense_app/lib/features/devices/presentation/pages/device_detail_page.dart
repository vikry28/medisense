import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/confirm_dialog.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/devices_repository.dart';
import '../cubit/devices_cubit.dart';

class DeviceDetailPage extends StatelessWidget {
  const DeviceDetailPage({super.key, required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        leading: AppHeaderIconAction(
          icon: Icons.arrow_back_ios_new_rounded,
          tooltip: 'Kembali',
          size: 40,
          iconSize: 18,
          onTap: () {
            if (context.canPop()) context.pop();
          },
        ),
        title: 'Detail perangkat',
        subtitle: 'Status, firmware & koneksi',
      ),
      body: BlocBuilder<DevicesCubit, DevicesState>(
        builder: (BuildContext context, DevicesState state) {
          final Device? device = _find(state.devices, deviceId);
          if (device == null) {
            return EmptyState(
              icon: Icons.sensors_off_outlined,
              title: 'Perangkat tidak ditemukan',
              message: 'Perangkat mungkin telah dilepas dari sesi lain. Segarkan daftar perangkat untuk memeriksa kembali.',
              action: FilledButton(
                onPressed: () async {
                  await context.read<DevicesCubit>().refresh();
                  if (context.mounted && context.canPop()) context.pop();
                },
                child: const Text('Segarkan perangkat'),
              ),
            );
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
                    onDismiss: () => context.read<DevicesCubit>().clearError(),
                  ),
                  const SizedBox(height: 16),
                ],
                _DeviceHeader(device: device),
                const SizedBox(height: 12),
                if (device.id == state.selectedDeviceId)
                  const _ActiveDeviceNotice()
                else
                  FilledButton.icon(
                    onPressed: state.mutating
                        ? null
                        : () {
                            context.read<DevicesCubit>().select(device.id);
                            showAppSnackBar(
                              context,
                              '${device.name} sekarang menjadi perangkat aktif.',
                            );
                          },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Use this device'),
                  ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Detail perangkat',
                  child: Column(
                    children: <Widget>[
                      InfoRow(
                        label: 'Kode perangkat',
                        value: device.deviceCode,
                        icon: Icons.qr_code_2,
                      ),
                      InfoRow(
                        label: 'Model',
                        value: device.type,
                        icon: Icons.memory,
                      ),
                      InfoRow(
                        label: 'Firmware',
                        value: device.firmwareVersion ?? 'Belum dilaporkan',
                        icon: Icons.system_update_alt,
                      ),
                      InfoRow(
                        label: 'Terakhir terlihat',
                        value: device.lastSeenAt == null
                            ? 'Belum pernah'
                            : formatDateTime(device.lastSeenAt!),
                        icon: Icons.schedule,
                      ),
                      InfoRow(
                        label: 'Terdaftar',
                        value: formatDateTime(device.createdAt),
                        icon: Icons.event_available_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Manajemen',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: state.mutating
                            ? null
                            : () => _rename(context, device),
                        icon: const Icon(Icons.drive_file_rename_outline),
                        label: const Text('Ganti nama perangkat'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: state.mutating
                            ? null
                            : () => _generatePairingCode(context, device),
                        icon: const Icon(Icons.key_outlined),
                        label: const Text('Buat kode pemasangan'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: state.mutating
                            ? null
                            : () => _unpair(context, device),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                        icon: const Icon(Icons.link_off),
                        label: const Text('Lepas perangkat'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Device? _find(List<Device> devices, String id) {
    for (final Device device in devices) {
      if (device.id == id) return device;
    }
    return null;
  }

  Future<void> _rename(BuildContext context, Device device) async {
    final TextEditingController controller = TextEditingController(
      text: device.name,
    );
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Ganti nama perangkat'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              validator: (String? value) {
                final String text = (value ?? '').trim();
                if (text.length < 2) {
                  return 'Masukkan nama minimal 2 karakter.';
                }
                if (text.length > 100) {
                  return 'Nama maksimal 100 karakter.';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text.trim());
                }
              },
              decoration: const InputDecoration(
                labelText: 'Nama perangkat',
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text.trim());
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (name == null || !context.mounted) return;

    final bool ok = await context.read<DevicesCubit>().rename(device.id, name);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok ? 'Nama perangkat diperbarui.' : 'Tidak dapat mengganti nama perangkat ini.',
      isError: !ok,
    );
  }

  Future<void> _generatePairingCode(BuildContext context, Device device) async {
    final PairingCode? code = await context
        .read<DevicesCubit>()
        .generatePairingCode(device.id);
    if (code == null || !context.mounted) return;
    await showDialog<void>(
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

  Future<void> _unpair(BuildContext context, Device device) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Lepas perangkat?',
      message:
          '${device.name} akan berhenti mengirim data ke akun Anda. Anda dapat memasangkannya kembali dengan kode perangkat dan kode pemasangan.',
      confirmLabel: 'Lepas',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final bool ok = await context.read<DevicesCubit>().unpair(device.id);
    if (!context.mounted) return;
    if (!ok) {
      showAppSnackBar(context, 'Tidak dapat melepas perangkat ini.', isError: true);
      return;
    }
    showAppSnackBar(context, '${device.name} telah dilepas.');
    if (context.canPop()) context.pop();
  }
}

class _DeviceHeader extends StatelessWidget {
  const _DeviceHeader({required this.device});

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

class _ActiveDeviceNotice extends StatelessWidget {
  const _ActiveDeviceNotice();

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
