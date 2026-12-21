import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../../core/utils/validators.dart';
import '../cubit/change_password_cubit.dart';

class ChangePasswordForm extends StatelessWidget {
  const ChangePasswordForm({
    super.key,
    required this.formKey,
    required this.currentController,
    required this.nextController,
    required this.confirmController,
    required this.state,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController currentController;
  final TextEditingController nextController;
  final TextEditingController confirmController;
  final ChangePasswordState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          const InlineNotice(
            message:
                'Mengubah kata sandi akan mengeluarkan semua sesi, termasuk perangkat ini.',
            tone: NoticeTone.info,
            icon: Icons.lock_reset,
          ),
          const SizedBox(height: 18),
          if (state.error != null) ...<Widget>[
            ErrorBanner(message: state.error!),
            const SizedBox(height: 16),
          ],
          PasswordField(
            controller: currentController,
            label: 'Kata sandi saat ini',
            enabled: !state.submitting,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.password],
            validator: (String? value) {
              if ((value ?? '').isEmpty) {
                return 'Masukkan kata sandi saat ini.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          PasswordField(
            controller: nextController,
            label: 'Kata sandi baru',
            enabled: !state.submitting,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.newPassword],
            helperText: 'Minimal 8 karakter dengan satu huruf dan satu angka.',
            validator: validatePassword,
          ),
          const SizedBox(height: 14),
          PasswordField(
            controller: confirmController,
            label: 'Konfirmasi kata sandi baru',
            enabled: !state.submitting,
            textInputAction: TextInputAction.done,
            validator: (String? value) =>
                validatePasswordConfirmation(value, nextController.text),
            onFieldSubmitted: (_) => onSubmit(),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Perbarui kata sandi',
            icon: Icons.lock_outline,
            loading: state.submitting,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
