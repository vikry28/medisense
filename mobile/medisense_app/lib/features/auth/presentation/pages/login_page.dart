import 'package:material_ui/material_ui.dart';

import 'auth_page.dart';
import '../widgets/auth_segmented_tabs.dart';

/// Route entry point for `/login`.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthPage(initialMode: AuthMode.login);
  }
}
