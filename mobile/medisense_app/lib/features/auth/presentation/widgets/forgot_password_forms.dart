import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/gradient_button.dart';
import '../../../../core/utils/validators.dart';
import '../cubit/forgot_password_cubit.dart';

class ForgotPasswordRequestForm extends StatelessWidget {
  const ForgotPasswordRequestForm({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.state,
    required this.codeSent,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final ForgotPasswordState state;
  final bool codeSent;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            controller: emailController,
            label: 'Alamat Email',
            hint: 'alex@medisense.id',
            prefixIcon: Icons.mail_outline,
            validator: validateAuthEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.email],
            enabled: !state.submitting,
            onFieldSubmitted: (_) => onSubmit(),
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 12),
          GradientButton(
            label: codeSent ? 'Kirim Ulang Kode' : 'Kirim Kode Reset',
            loadingLabel: 'Mengirim...',
            loading: state.requestingCode,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

class ForgotPasswordResetForm extends StatelessWidget {
  const ForgotPasswordResetForm({
    super.key,
    required this.formKey,
    required this.codeController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.state,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController codeController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final ForgotPasswordState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            controller: codeController,
            label: 'Kode Reset',
            hint: '123456',
            prefixIcon: Icons.pin_outlined,
            validator: validateOtp,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            enabled: !state.submitting,
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: newPasswordController,
            label: 'Kata Sandi Baru',
            hint: 'Minimal 8 karakter',
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            showVisibilityToggle: true,
            validator: validateAuthPassword,
            textInputAction: TextInputAction.next,
            enabled: !state.submitting,
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: confirmPasswordController,
            label: 'Konfirmasi Kata Sandi',
            hint: 'Ulangi kata sandi baru',
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            showVisibilityToggle: true,
            validator: (String? value) => validateAuthPasswordConfirmation(
              value,
              newPasswordController.text,
            ),
            textInputAction: TextInputAction.done,
            enabled: !state.submitting,
            onFieldSubmitted: (_) => onSubmit(),
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: 'Atur Ulang Kata Sandi',
            loadingLabel: 'Menyimpan...',
            loading: state.resettingPassword,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
