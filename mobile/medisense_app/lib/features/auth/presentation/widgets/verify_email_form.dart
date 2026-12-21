import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../../core/utils/validators.dart';
import '../cubit/verify_email_cubit.dart';
import 'auth_scaffold.dart';

class VerifyEmailForm extends StatelessWidget {
  const VerifyEmailForm({
    super.key,
    required this.formKey,
    required this.otpController,
    required this.state,
    required this.cooldown,
    required this.onSubmit,
    required this.onResend,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController otpController;
  final VerifyEmailState state;
  final int cooldown;
  final Future<void> Function() onSubmit;
  final Future<void> Function() onResend;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (state.error != null) ...<Widget>[
            ErrorBanner(message: state.error!),
            const SizedBox(height: 16),
          ],
          const AuthHint(
            message:
                'The code expires after 10 minutes. Check your spam folder if it does not arrive.',
            icon: Icons.mark_email_unread_outlined,
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: otpController,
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
            onFieldSubmitted: (_) => unawaited(onSubmit()),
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
            onPressed: onSubmit,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: state.resending || cooldown > 0 ? null : onResend,
            child: Text(
              cooldown > 0
                  ? 'Resend code in ${cooldown}s'
                  : state.resending
                  ? 'Sending a new code…'
                  : 'Resend code',
            ),
          ),
        ],
      ),
    );
  }
}
