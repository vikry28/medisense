import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/slide_to_start_button.dart';
import '../../../../core/utils/validators.dart';
import '../cubit/login_cubit.dart';
import 'social_auth_buttons.dart';

class AuthLoginForm extends StatelessWidget {
  const AuthLoginForm({
    super.key,
    required this.formKey,
    required this.identifierController,
    required this.passwordController,
    required this.sliderKey,
    required this.state,
    required this.remember,
    required this.onRememberChanged,
    required this.onSubmit,
    required this.onSocialSelected,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController identifierController;
  final TextEditingController passwordController;
  final GlobalKey<SlideToStartButtonState> sliderKey;
  final LoginState state;
  final bool remember;
  final ValueChanged<bool> onRememberChanged;
  final Future<void> Function() onSubmit;
  final Future<void> Function(SocialAuthProvider provider) onSocialSelected;

  @override
  Widget build(BuildContext context) {

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            controller: identifierController,
            label: 'Email atau ID Medis',
            hint: 'Masukkan email atau ID medis',
            prefixIcon: Icons.mail_outline,
            validator: validateAuthIdentifier,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.username],
            enabled: !state.submitting,
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: passwordController,
            label: 'Kata Sandi',
            hint: 'Masukkan kata sandi',
            prefixIcon: Icons.lock_outline,
            validator: validateAuthPassword,
            obscureText: true,
            showVisibilityToggle: true,
            visibilityShowTooltip: 'Lihat kata sandi',
            visibilityHideTooltip: 'Sembunyikan kata sandi',
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            enabled: !state.submitting,
            onFieldSubmitted: (_) => unawaited(onSubmit()),
            style: AppTextFieldStyle.auth,
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: <Widget>[
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: remember,
                      activeColor: const Color(0xFF2878D0),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: state.submitting
                          ? null
                          : (bool? value) =>
                                onRememberChanged(value ?? false),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Ingat Saya',
                    style: TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.push('/forgot-password'),
                child: const Text(
                  'Lupa Kata Sandi?',
                  style: TextStyle(
                    color: Color(0xFF2878D0),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          SlideToStartButton(
            key: sliderKey,
            label: 'GESER UNTUK MASUK',
            loadingLabel: 'Memverifikasi kredensial...',
            loading: state.submitting,
            height: 56,
            thumbSize: 44,
            onCompleted: () => unawaited(onSubmit()),
            onTrackTap: () => unawaited(onSubmit()),
          ),
          const SizedBox(height: 14),
          SocialAuthButtons(
            enabled: !state.submitting,
            busyProvider: switch (state.method) {
              LoginMethod.google => SocialAuthProvider.google,
              LoginMethod.passkey => SocialAuthProvider.biometric,
              _ => null,
            },
            onSelected: (SocialAuthProvider provider) =>
                unawaited(onSocialSelected(provider)),
          ),
        ],
      ),
    );
  }
}
