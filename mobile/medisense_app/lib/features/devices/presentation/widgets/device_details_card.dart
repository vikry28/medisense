import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/utils/formatters.dart';

class DeviceDetailsCard extends StatelessWidget {
  const DeviceDetailsCard({super.key, required this.device});

  final Device device;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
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
    );
  }
}
