import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/utils/validators.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/gradient_button.dart';
import '../../../../core/ui/widgets/slide_to_start_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../cubit/login_cubit.dart';
import '../cubit/register_cubit.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';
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
    setState(() => _showRegisterSuccess = false);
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
            _showMessage(
              state.method == LoginMethod.password
                  ? 'Kredensial tidak cocok. Silakan coba lagi.'
                  : state.error!,
              isError: true,
            );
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
                  _buildLoginForm(login)
                else
                  _buildRegisterForm(register),
              ],
            ),
            AuthFooter(mode: _mode, onSwitch: _switchMode),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm(LoginState state) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            controller: _identifier,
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
            controller: _loginPassword,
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
            onFieldSubmitted: (_) => unawaited(_submitLogin()),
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
                      value: _remember,
                      activeColor: const Color(0xFF2878D0),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: state.submitting
                          ? null
                          : (bool? value) =>
                                setState(() => _remember = value ?? false),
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
            key: _loginSliderKey,
            label: 'GESER UNTUK MASUK',
            loadingLabel: 'Memverifikasi kredensial...',
            loading: state.submitting,
            height: 56,
            thumbSize: 44,
            onCompleted: () => unawaited(_submitLogin()),
            onTrackTap: () => unawaited(_submitLogin()),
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
                unawaited(_handleSocial(provider)),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(RegisterState state) {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_showRegisterSuccess) ...<Widget>[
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
            controller: _name,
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
            controller: _registerEmail,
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
            controller: _registerPassword,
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
            controller: _confirmPassword,
            label: 'Konfirmasi Kata Sandi *',
            hint: 'Ulangi kata sandi',
            prefixIcon: Icons.verified_user_outlined,
            validator: (String? value) =>
                validateAuthPasswordConfirmation(value, _registerPassword.text),
            obscureText: true,
            showVisibilityToggle: true,
            visibilityShowTooltip: 'Lihat kata sandi',
            visibilityHideTooltip: 'Sembunyikan kata sandi',
            textInputAction: TextInputAction.done,
            enabled: !state.submitting,
            onFieldSubmitted: (_) => unawaited(_submitRegister()),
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
                  value: _terms,
                  activeColor: const Color(0xFF2878D0),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: state.submitting
                      ? null
                      : (bool? value) =>
                            setState(() => _terms = value ?? false),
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
            onPressed: () => unawaited(_submitRegister()),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
