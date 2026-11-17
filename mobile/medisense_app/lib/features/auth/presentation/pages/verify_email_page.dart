import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../cubit/verify_email_cubit.dart';
import '../widgets/auth_scaffold.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VerifyEmailCubit>(
      create: (BuildContext context) => getIt<VerifyEmailCubit>(),
      child: _VerifyEmailView(email: email),
    );
  }
}

class _VerifyEmailView extends StatefulWidget {
  const _VerifyEmailView({required this.email});

  final String email;

  @override
  State<_VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends State<_VerifyEmailView> {
  static const int _defaultCooldown = 60;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _otp = TextEditingController();

  Timer? _timer;
  int _cooldown = 0;

  @override
  void initState() {
    super.initState();
    if (widget.email.isNotEmpty) _startCooldown(_defaultCooldown);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _timer?.cancel();
    final int safe = seconds <= 0 ? 0 : seconds;
    setState(() => _cooldown = safe);
    if (safe == 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _cooldown = _cooldown - 1);
      if (_cooldown <= 0) timer.cancel();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context.read<VerifyEmailCubit>().submit(
      email: widget.email,
      otp: _otp.text,
    );
  }

  Future<void> _resend() async {
    if (_cooldown > 0) return;
    _startCooldown(_defaultCooldown);
    await context.read<VerifyEmailCubit>().resend(widget.email);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    if (widget.email.isEmpty) {
      return AuthScaffold(
        title: 'Verify your email',
        subtitle: 'We lost track of the address to verify.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const ErrorBanner(
              message: 'Start again from the registration screen.',
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Create an account',
              onPressed: () => context.go('/register'),
            ),
          ],
        ),
      );
    }

    return BlocConsumer<VerifyEmailCubit, VerifyEmailState>(
      listener: (BuildContext context, VerifyEmailState state) {
        if (state.user != null) {
          context.read<AuthBloc>().add(AuthSignedIn(state.user!));
          return;
        }
        if (state.info != null) {
          showAppSnackBar(context, state.info!);
          _startCooldown(state.resendAfterSeconds);
        }
      },
      builder: (BuildContext context, VerifyEmailState state) {
        return AuthScaffold(
          title: 'Verify your email',
          subtitle: 'Enter the 6-digit code we sent to ${widget.email}.',
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('Wrong address?'),
              TextButton(
                onPressed: state.submitting ? null : () => context.go('/login'),
                child: const Text('Back to sign in'),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (state.error != null) ...<Widget>[
                  ErrorBanner(message: state.error!),
                  const SizedBox(height: 16),
                ],
                const AuthHint(
                  message: 'The code expires after 10 minutes. Check your spam folder if it does not arrive.',
                  icon: Icons.mark_email_unread_outlined,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _otp,
                  enabled: !state.submitting,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  autofocus: true,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: theme.textTheme.headlineSmall?.copyWith(
                    letterSpacing: 10,
                    fontWeight: FontWeight.w700,
                  ),
                  validator: validateOtp,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Verification code',
                    counterText: '',
                    prefixIcon: Icon(Icons.pin_outlined),
                  ),
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Verify email',
                  loading: state.submitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: state.resending || _cooldown > 0 ? null : _resend,
                  child: Text(
                    _cooldown > 0
                        ? 'Resend code in ${_cooldown}s'
                        : state.resending
                        ? 'Sending a new code…'
                        : 'Resend code',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
