import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../cubit/verify_email_cubit.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/verify_email_form.dart';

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
    if (widget.email.isNotEmpty) {
      _cooldown = _defaultCooldown;
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldown <= 1) {
        timer.cancel();
        setState(() => _cooldown = 0);
        return;
      }
      setState(() => _cooldown--);
    });
  }

  void _startCooldown(int seconds) {
    _timer?.cancel();
    final int safe = seconds <= 0 ? 0 : seconds;
    setState(() => _cooldown = safe);
    if (safe > 0) _startTimer();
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
          child: VerifyEmailForm(
            formKey: _formKey,
            otpController: _otp,
            state: state,
            cooldown: _cooldown,
            onSubmit: _submit,
            onResend: () async => unawaited(_resend()),
          ),
        );
      },
    );
  }
}
