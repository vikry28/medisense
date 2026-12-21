import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/utils/validators.dart';

class ProfileInfoCard extends StatelessWidget {
  const ProfileInfoCard({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.timezoneController,
    required this.saving,
    required this.onPickTimezone,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController timezoneController;
  final bool saving;
  final VoidCallback onPickTimezone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;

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
                  blurRadius: 24,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Informasi Pribadi', style: context.typography.sectionTitle),
          const SizedBox(height: 4),
          Text(
            'Nama akan ditampilkan di dashboard dan laporan.',
            style: context.typography.cardSubtitle,
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: nameController,
            label: 'Nama lengkap',
            hint: 'Masukkan nama lengkap',
            prefixIcon: Icons.person_outline,
            enabled: !saving,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: validateName,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: emailController,
            label: 'Alamat email',
            prefixIcon: Icons.alternate_email,
            enabled: false,
            helperText:
                'Email terhubung dengan akun dan tidak dapat diubah.',
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: timezoneController,
            label: 'Zona waktu',
            hint: 'Pilih zona waktu',
            prefixIcon: Icons.public,
            enabled: !saving,
            readOnly: true,
            onTap: saving ? null : onPickTimezone,
            suffixIcon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
