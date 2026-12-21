import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/utils/formatters.dart';

class ProfileAccountCard extends StatelessWidget {
  const ProfileAccountCard({
    super.key,
    required this.name,
    required this.email,
    required this.timezone,
    required this.createdAt,
    required this.onEditTap,
  });

  final String name;
  final String email;
  final String timezone;
  final DateTime createdAt;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(brightness),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder(brightness)),
        boxShadow: brightness == Brightness.light
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Informasi Akun',
                  style: context.typography.sectionTitle,
                ),
              ),
              TextButton.icon(
                onPressed: onEditTap,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Ubah'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Nama lengkap',
            value: name,
            icon: Icons.person_outline,
          ),
          InfoRow(
            label: 'Email',
            value: email,
            icon: Icons.alternate_email,
          ),
          InfoRow(
            label: 'Zona waktu',
            value: timezone,
            icon: Icons.public,
          ),
          InfoRow(
            label: 'Bergabung sejak',
            value: formatDateTime(createdAt),
            icon: Icons.event_available_outlined,
          ),
        ],
      ),
    );
  }
}
