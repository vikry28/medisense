import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/confirm_dialog.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../domain/devices_repository.dart';
import '../cubit/devices_cubit.dart';
import '../widgets/active_device_notice.dart';
import '../widgets/device_details_card.dart';
import '../widgets/device_info_header.dart';
import '../widgets/device_management_card.dart';
import '../widgets/pairing_code_dialog.dart';
import '../widgets/rename_device_dialog.dart';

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
                DeviceInfoHeader(device: device),
                const SizedBox(height: 12),
                if (device.id == state.selectedDeviceId)
                  const ActiveDeviceNotice()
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
                DeviceDetailsCard(device: device),
                const SizedBox(height: 16),
                DeviceManagementCard(
                  mutating: state.mutating,
                  onRename: () => _rename(context, device),
                  onGeneratePairingCode: () =>
                      _generatePairingCode(context, device),
                  onUnpair: () => _unpair(context, device),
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
    final String? name = await showRenameDeviceDialog(
      context,
      initialName: device.name,
    );
    if (name == null || !context.mounted) return;

    final bool ok = await context.read<DevicesCubit>().rename(device.id, name);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok
          ? 'Nama perangkat diperbarui.'
          : 'Tidak dapat mengganti nama perangkat ini.',
      isError: !ok,
    );
  }

  Future<void> _generatePairingCode(BuildContext context, Device device) async {
    final PairingCode? code = await context
        .read<DevicesCubit>()
        .generatePairingCode(device.id);
    if (code == null || !context.mounted) return;
    await showPairingCodeDialog(context, code);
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
      showAppSnackBar(
        context,
        'Tidak dapat melepas perangkat ini.',
        isError: true,
      );
      return;
    }
    showAppSnackBar(context, '${device.name} telah dilepas.');
    if (context.canPop()) context.pop();
  }
}
