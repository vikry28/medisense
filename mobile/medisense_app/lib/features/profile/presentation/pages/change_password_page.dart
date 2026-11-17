import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/password_field.dart';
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
          'Password updated. Sign in again with your new password.',
        );
        context.read<AuthBloc>().add(
          const AuthLogoutRequested(
            message: 'Password updated. Sign in with your new password.',
          ),
        );
      },
      builder: (BuildContext context, ChangePasswordState state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Change password')),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: <Widget>[
                  const InlineNotice(
                    message: 'Changing your password signs out every session, including this device.',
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
                    label: 'Current password',
                    enabled: !state.submitting,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.password],
                    validator: (String? value) {
                      if ((value ?? '').isEmpty) {
                        return 'Enter your current password.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  PasswordField(
                    controller: _next,
                    label: 'New password',
                    enabled: !state.submitting,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    helperText:
                        'At least 8 characters with one letter and one digit.',
                    validator: validatePassword,
                  ),
                  const SizedBox(height: 14),
                  PasswordField(
                    controller: _confirm,
                    label: 'Confirm new password',
                    enabled: !state.submitting,
                    textInputAction: TextInputAction.done,
                    validator: (String? value) =>
                        validatePasswordConfirmation(value, _next.text),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Update password',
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
