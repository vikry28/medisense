import 'package:material_ui/material_ui.dart';

import 'auth_segmented_tabs.dart';

class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key, required this.mode, required this.onSwitch});

  final AuthMode mode;
  final ValueChanged<AuthMode> onSwitch;

  @override
  Widget build(BuildContext context) {
    final bool login = mode == AuthMode.login;

    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              login ? 'Belum memiliki akun?' : 'Sudah memiliki akun?',
              style: const TextStyle(
                color: Color(0xFF475569),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            GestureDetector(
              onTap: () => onSwitch(login ? AuthMode.register : AuthMode.login),
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  login ? 'Buat Akun Baru' : 'Masuk di sini',
                  style: TextStyle(
                    color: Color(0xFF2878D0),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0x14F1F5F9),
            border: Border.all(color: const Color(0x0FE2E8F0)),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: Color(0xFF18A999),
              ),
              SizedBox(width: 6),
              Text(
                'Terkoneksi aman dengan enkripsi AES-256 IoT Healthcare',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
