import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../cubit/forgot_password_cubit.dart';
import '../widgets/auth_header.dart';
import '../widgets/forgot_password_forms.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ForgotPasswordCubit>(
      create: (_) => getIt<ForgotPasswordCubit>(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final GlobalKey<FormState> _requestFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _resetFormKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    FocusScope.of(context).unfocus();
    if (!(_requestFormKey.currentState?.validate() ?? false)) return;
    await context.read<ForgotPasswordCubit>().submit(_email.text);
  }

  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;
    await context.read<ForgotPasswordCubit>().reset(
      email: _email.text,
      code: _code.text,
      newPassword: _newPassword.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listener: (BuildContext context, ForgotPasswordState state) {
        if (state.status == ForgotPasswordStatus.codeSent) {
          setState(() => _codeSent = true);
          showAppSnackBar(
            context,
            'Kode reset kata sandi telah dikirim ke email Anda.',
          );
        }
        if (state.status == ForgotPasswordStatus.resetSuccess) {
          showAppSnackBar(context, 'Kata sandi berhasil diatur ulang.');
          context.go('/login');
        }
        if (state.status == ForgotPasswordStatus.failure &&
            state.error != null) {
          showAppSnackBar(context, state.error!, isError: true);
        }
      },
      builder: (BuildContext context, ForgotPasswordState state) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth,
                    minHeight: constraints.maxHeight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const AuthHeader(),
                      Transform.translate(
                        offset: const Offset(0, -16),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(32),
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Color(0x140F172A),
                                blurRadius: 25,
                                offset: Offset(0, -8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const Text(
                                'Lupa Kata Sandi',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF102A43),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Masukkan email terdaftar Anda. Kami akan mengirimkan kode untuk mengatur ulang kata sandi.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 12,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ForgotPasswordRequestForm(
                                formKey: _requestFormKey,
                                emailController: _email,
                                state: state,
                                codeSent: _codeSent,
                                onSubmit: _requestCode,
                              ),
                              const SizedBox(height: 20),
                              const Divider(height: 1),
                              const SizedBox(height: 20),
                              ForgotPasswordResetForm(
                                formKey: _resetFormKey,
                                codeController: _code,
                                newPasswordController: _newPassword,
                                confirmPasswordController: _confirmPassword,
                                state: state,
                                onSubmit: _resetPassword,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: state.submitting
                                    ? null
                                    : () => context.go('/login'),
                                child: const Text(
                                  'Kembali ke Masuk',
                                  style: TextStyle(
                                    color: Color(0xFF2878D0),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
