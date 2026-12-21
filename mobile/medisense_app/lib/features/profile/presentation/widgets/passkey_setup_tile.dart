import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/logging/app_exception.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../auth/domain/auth_repository.dart';

class PasskeySetupTile extends StatefulWidget {
  const PasskeySetupTile({super.key});

  @override
  State<PasskeySetupTile> createState() => _PasskeySetupTileState();
}

class _PasskeySetupTileState extends State<PasskeySetupTile> {
  bool _busy = false;

  Future<void> _enable() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await getIt<AuthRepository>().registerPasskey(name: 'Perangkat ini');
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Login biometrik aktif. Gunakan tombol Biometrik saat masuk.',
      );
    } on AppException catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, _messageFor(error), isError: true);
    } on Object {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Aktivasi biometrik gagal. Coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _messageFor(AppException error) {
    switch (error.code) {
      case 'AUTH_PASSKEY_CANCELLED':
        return 'Aktivasi biometrik dibatalkan.';
      case 'AUTH_PASSKEY_ALREADY_REGISTERED':
        return 'Biometrik untuk akun ini sudah aktif di perangkat ini.';
      case 'AUTH_PASSKEY_NOT_CONFIGURED':
        return 'Login biometrik belum dikonfigurasi di server.';
      case 'AUTH_PASSKEY_UNAVAILABLE':
      case 'AUTH_PASSKEY_NO_CREDENTIAL':
      case 'AUTH_PASSKEY_FAILED':
        return error.message.isNotEmpty
            ? error.message
            : 'Aktivasi biometrik gagal. Coba lagi.';
      default:
        return error.userMessage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: _busy ? null : _enable,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2878D0).withValues(alpha: 0.18)
                    : const Color(0xFFE8F1FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.fingerprint,
                size: 20,
                color: AppColors.adaptive(
                  theme.brightness,
                  const Color(0xFF2878D0),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Login biometrik', style: context.typography.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    _busy
                        ? 'Membuka verifikasi biometrik...'
                        : 'Aktifkan sidik jari atau wajah untuk masuk lebih cepat.',
                    style: context.typography.cardSubtitle,
                  ),
                ],
              ),
            ),
            if (_busy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
