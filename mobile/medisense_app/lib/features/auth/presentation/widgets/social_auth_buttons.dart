import 'package:material_ui/material_ui.dart';

enum SocialAuthProvider { google, apple, biometric }

/// Alternative sign-in options from the HTML design.
class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({
    super.key,
    required this.onSelected,
    this.enabled = true,
    this.busyProvider,
  });

  final ValueChanged<SocialAuthProvider> onSelected;
  final bool enabled;
  final SocialAuthProvider? busyProvider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Atau lanjutkan dengan',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            for (final SocialAuthProvider provider in SocialAuthProvider.values)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: provider == SocialAuthProvider.google ? 0 : 5,
                    right: provider == SocialAuthProvider.biometric ? 0 : 5,
                  ),
                  child: _ProviderButton(
                    provider: provider,
                    enabled: enabled,
                    busy: busyProvider == provider,
                    onTap: () => onSelected(provider),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.provider,
    required this.onTap,
    this.enabled = true,
    this.busy = false,
  });

  final SocialAuthProvider provider;
  final VoidCallback onTap;
  final bool enabled;
  final bool busy;

  IconData get _icon {
    switch (provider) {
      case SocialAuthProvider.google:
        return Icons.g_mobiledata;
      case SocialAuthProvider.apple:
        return Icons.apple;
      case SocialAuthProvider.biometric:
        return Icons.fingerprint;
    }
  }

  Color get _iconColor {
    switch (provider) {
      case SocialAuthProvider.google:
        return const Color(0xFF4285F4);
      case SocialAuthProvider.apple:
        return const Color(0xFF0F172A);
      case SocialAuthProvider.biometric:
        return const Color(0xFF2878D0);
    }
  }

  String get _label {
    switch (provider) {
      case SocialAuthProvider.google:
        return 'Google';
      case SocialAuthProvider.apple:
        return 'Apple';
      case SocialAuthProvider.biometric:
        return 'Biometrik';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (busy)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _iconColor,
                  ),
                )
              else
                Icon(_icon, size: 16, color: _iconColor),
              const SizedBox(width: 6),
              Text(
                _label,
                style: const TextStyle(
                  color: Color(0xFF334155),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
