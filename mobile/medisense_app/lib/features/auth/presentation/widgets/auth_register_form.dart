import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/gradient_button.dart';
import '../../../../core/utils/validators.dart';
import '../cubit/register_cubit.dart';

class AuthRegisterForm extends StatelessWidget {
  const AuthRegisterForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.state,
    required this.showSuccess,
    required this.terms,
    required this.onTermsChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final RegisterState state;
  final bool showSuccess;
  final bool terms;
  final ValueChanged<bool> onTermsChanged;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (showSuccess) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                border: Border.all(color: const Color(0xFFA7F3D0)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Color(0xFF059669),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pendaftaran berhasil! Akun Anda siap digunakan. Mengalihkan...',
                      style: TextStyle(
                        color: Color(0xFF065F46),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          AppTextField(
            controller: nameController,
            label: 'Nama Lengkap *',
            hint: 'dr. Alex Pratama, Sp.JP',
            prefixIcon: Icons.person_outline,
            validator: validateAuthName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.name],
            enabled: !state.submitting,
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: emailController,
            label: 'Alamat Email *',
            hint: 'alex@medisense.id',
            prefixIcon: Icons.mail_outline,
            validator: validateAuthEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.newUsername],
            enabled: !state.submitting,
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const <Widget>[
              Text(
                'Kata Sandi *',
                style: TextStyle(
                  color: Color(0xFF334155),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Min. 8 Karakter',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AppTextField(
            controller: passwordController,
            hint: 'Buat kata sandi aman',
            prefixIcon: Icons.lock_outline,
            validator: validateAuthPassword,
            obscureText: true,
            showVisibilityToggle: true,
            visibilityShowTooltip: 'Lihat kata sandi',
            visibilityHideTooltip: 'Sembunyikan kata sandi',
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.newPassword],
            enabled: !state.submitting,
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: confirmPasswordController,
            label: 'Konfirmasi Kata Sandi *',
            hint: 'Ulangi kata sandi',
            prefixIcon: Icons.verified_user_outlined,
            validator: (String? value) => validateAuthPasswordConfirmation(
              value,
              passwordController.text,
            ),
            obscureText: true,
            showVisibilityToggle: true,
            visibilityShowTooltip: 'Lihat kata sandi',
            visibilityHideTooltip: 'Sembunyikan kata sandi',
            textInputAction: TextInputAction.done,
            enabled: !state.submitting,
            onFieldSubmitted: (_) => unawaited(onSubmit()),
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 20,
                height: 20,
                child: Checkbox(
                  value: terms,
                  activeColor: const Color(0xFF2878D0),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: state.submitting
                      ? null
                      : (bool? value) => onTermsChanged(value ?? false),
                ),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 11,
                      height: 1.3,
                    ),
                    children: <TextSpan>[
                      TextSpan(text: 'Saya menyetujui '),
                      TextSpan(
                        text: 'Syarat & Ketentuan',
                        style: TextStyle(
                          color: Color(0xFF2878D0),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: ' serta '),
                      TextSpan(
                        text: 'Kebijakan Privasi',
                        style: TextStyle(
                          color: Color(0xFF2878D0),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: ' MediSense Telemetri'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          GradientButton(
            label: 'Daftar Sekarang →',
            loadingLabel: 'Mendaftarkan Akun...',
            loading: state.submitting,
            onPressed: () => unawaited(onSubmit()),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
