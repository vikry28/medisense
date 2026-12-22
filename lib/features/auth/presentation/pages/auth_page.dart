import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/slide_to_start_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../cubit/login_cubit.dart';
import '../cubit/register_cubit.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_login_form.dart';
import '../widgets/auth_register_form.dart';
import '../widgets/auth_segmented_tabs.dart';
import '../widgets/social_auth_buttons.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.initialMode,
    this.loginCubit,
    this.registerCubit,
    this.authBloc,
  });

  final AuthMode initialMode;
  final LoginCubit? loginCubit;
  final RegisterCubit? registerCubit;
  final AuthBloc? authBloc;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthBloc>.value(value: authBloc ?? getIt<AuthBloc>()),
        // Injected cubits are owned by the caller; only create-and-own the
        // instances that come from the service locator.
        if (loginCubit != null)
          BlocProvider<LoginCubit>.value(value: loginCubit!)
        else
          BlocProvider<LoginCubit>(create: (_) => getIt<LoginCubit>()),
        if (registerCubit != null)
          BlocProvider<RegisterCubit>.value(value: registerCubit!)
        else
          BlocProvider<RegisterCubit>(create: (_) => getIt<RegisterCubit>()),
      ],
      child: _AuthView(initialMode: initialMode),
    );
  }
}

class _AuthView extends StatefulWidget {
  const _AuthView({required this.initialMode});

  final AuthMode initialMode;

  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  late AuthMode _mode = widget.initialMode;

  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _registerFormKey = GlobalKey<FormState>();
  final GlobalKey<SlideToStartButtonState> _loginSliderKey =
      GlobalKey<SlideToStartButtonState>();

  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _loginPassword = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _registerEmail = TextEditingController();
  final TextEditingController _registerPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  bool _remember = true;
  bool _terms = true;
  bool _showRegisterSuccess = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _identifier.dispose();
    _loginPassword.dispose();
    _name.dispose();
    _registerEmail.dispose();
    _registerPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _switchMode(AuthMode mode) {
    if (mode == _mode) return;
    FocusScope.of(context).unfocus();
    setState(() => _mode = mode);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    showAppSnackBar(context, message, isError: isError);
  }

  Future<void> _submitLogin() async {
    FocusScope.of(context).unfocus();
    if (!(_loginFormKey.currentState?.validate() ?? false)) {
      _loginSliderKey.currentState?.reset();
      return;
    }
    await context.read<LoginCubit>().submit(
      email: _identifier.text,
      password: _loginPassword.text,
    );
  }

  Future<void> _submitRegister() async {
    FocusScope.of(context).unfocus();
    if (!(_registerFormKey.currentState?.validate() ?? false)) return;
    if (mounted) setState(() => _showRegisterSuccess = false);
    await context.read<RegisterCubit>().submit(
      name: _name.text,
      email: _registerEmail.text,
      password: _registerPassword.text,
    );
  }

  Future<void> _navigateAfterRegister(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    context.go('/verify-email?email=${Uri.encodeComponent(email)}');
  }

  Future<void> _handleSocial(SocialAuthProvider provider) async {
    switch (provider) {
      case SocialAuthProvider.google:
        await context.read<LoginCubit>().submitGoogle();
      case SocialAuthProvider.apple:
        _showMessage(
          'Login Apple belum tersedia pada versi ini.',
          isError: true,
        );
      case SocialAuthProvider.biometric:
        await context.read<LoginCubit>().submitPasskey();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (AuthState previous, AuthState current) =>
          current.message != null && current.message != previous.message,
      listener: (BuildContext context, AuthState state) {
        _showMessage(state.message!);
      },
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (BuildContext context, LoginState state) {
          if (state.submitting) return;
          if (state.user != null) {
            _showMessage('Autentikasi berhasil! Mengalihkan ke Dashboard...');
            context.read<AuthBloc>().add(AuthSignedIn(state.user!));
            return;
          }
          final String? email = state.needsVerificationEmail;
          if (email != null) {
            context.read<LoginCubit>().clearError();
            context.push('/verify-email?email=${Uri.encodeComponent(email)}');
            return;
          }
          if (state.error != null) {
            _loginSliderKey.currentState?.reset();
            _showMessage(state.error!, isError: true);
          }
        },
        builder: (BuildContext context, LoginState login) {
          return BlocConsumer<RegisterCubit, RegisterState>(
            listener: (BuildContext context, RegisterState state) {
              if (state.submitting) return;
              if (state.outcome != null) {
                setState(() => _showRegisterSuccess = true);
                _showMessage(
                  'Pendaftaran berhasil! Akun Anda siap digunakan. Mengalihkan...',
                );
                unawaited(_navigateAfterRegister(state.outcome!.user.email));
                return;
              }
              if (state.error != null) {
                _showMessage(state.error!, isError: true);
              }
            },
            builder: (BuildContext context, RegisterState register) {
              return _buildFrame(login, register);
            },
          );
        },
      ),
    );
  }

  Widget _buildFrame(LoginState login, RegisterState register) {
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
              child: SizedBox(
                width: constraints.maxWidth,
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: Colors.white),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const AuthHeader(),
                      Transform.translate(
                        offset: const Offset(0, -16),
                        child: _buildSheet(login, register),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSheet(LoginState login, RegisterState register) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 620),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AuthSegmentedTabs(mode: _mode, onChanged: _switchMode),
                const SizedBox(height: 18),
                if (_mode == AuthMode.login)
                  AuthLoginForm(
                    formKey: _loginFormKey,
                    identifierController: _identifier,
                    passwordController: _loginPassword,
                    sliderKey: _loginSliderKey,
                    state: login,
                    remember: _remember,
                    onRememberChanged: (bool value) =>
                        setState(() => _remember = value),
                    onSubmit: _submitLogin,
                    onSocialSelected: _handleSocial,
                  )
                else
                  AuthRegisterForm(
                    formKey: _registerFormKey,
                    nameController: _name,
                    emailController: _registerEmail,
                    passwordController: _registerPassword,
                    confirmPasswordController: _confirmPassword,
                    state: register,
                    showSuccess: _showRegisterSuccess,
                    terms: _terms,
                    onTermsChanged: (bool value) =>
                        setState(() => _terms = value),
                    onSubmit: _submitRegister,
                  ),
              ],
            ),
            AuthFooter(mode: _mode, onSwitch: _switchMode),
          ],
        ),
      ),
    );
  }
}
