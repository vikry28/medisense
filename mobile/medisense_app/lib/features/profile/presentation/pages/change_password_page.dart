import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../cubit/change_password_cubit.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChangePasswordCubit>(
      create: (BuildContext context) => getIt<ChangePasswordCubit>(),
      child: const _ChangePasswordView(),
    );
  }
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context.read<ChangePasswordCubit>().submit(
      currentPassword: _current.text,
      newPassword: _next.text,
      confirmPassword: _confirm.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listenWhen: (ChangePasswordState previous, ChangePasswordState current) {
        return current.done && !previous.done;
      },
      listener: (BuildContext context, ChangePasswordState state) {
        showAppSnackBar(
          context,
          'Kata sandi diperbarui. Masuk kembali dengan kata sandi baru Anda.',
        );
        context.read<AuthBloc>().add(
          const AuthLogoutRequested(
            message: 'Kata sandi diperbarui. Masuk dengan kata sandi baru Anda.',
          ),
        );
      },
      builder: (BuildContext context, ChangePasswordState state) {
        return Scaffold(
          appBar: AppHeader(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            leading: AppHeaderIconAction(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Kembali',
              size: 40,
              iconSize: 18,
              onTap: () {
                if (context.canPop()) context.pop();
              },
            ),
            title: 'Ubah kata sandi',
            subtitle: 'Keamanan & kredensial akun',
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: <Widget>[
                  const InlineNotice(
                    message: 'Mengubah kata sandi akan mengeluarkan semua sesi, termasuk perangkat ini.',
                    tone: NoticeTone.info,
                    icon: Icons.lock_reset,
                  ),
                  const SizedBox(height: 18),
                  if (state.error != null) ...<Widget>[
                    ErrorBanner(message: state.error!),
                    const SizedBox(height: 16),
                  ],
                  PasswordField(
                    controller: _current,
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
                    controller: _next,
                    label: 'Kata sandi baru',
                    enabled: !state.submitting,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    helperText:
                        'Minimal 8 karakter dengan satu huruf dan satu angka.',
                    validator: validatePassword,
                  ),
                  const SizedBox(height: 14),
                  PasswordField(
                    controller: _confirm,
                    label: 'Konfirmasi kata sandi baru',
                    enabled: !state.submitting,
                    textInputAction: TextInputAction.done,
                    validator: (String? value) =>
                        validatePasswordConfirmation(value, _next.text),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Perbarui kata sandi',
                    icon: Icons.lock_outline,
                    loading: state.submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
