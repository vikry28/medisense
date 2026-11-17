import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/password_field.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../cubit/login_cubit.dart';
import '../widgets/auth_scaffold.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginCubit>(
      create: (BuildContext context) => getIt<LoginCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context.read<LoginCubit>().submit(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? authMessage = context.select<AuthBloc, String?>(
      (AuthBloc bloc) => bloc.state.message,
    );

    return BlocConsumer<LoginCubit, LoginState>(
      listener: (BuildContext context, LoginState state) {
        final AuthBloc auth = context.read<AuthBloc>();
        if (state.user != null) {
          auth.add(AuthSignedIn(state.user!));
          return;
        }
        final String? email = state.needsVerificationEmail;
        if (email != null) {
          context.read<LoginCubit>().clearError();
          context.push('/verify-email?email=${Uri.encodeComponent(email)}');
        }
      },
      builder: (BuildContext context, LoginState state) {
        return AuthScaffold(
          title: 'Welcome back',
          subtitle:
              'Sign in to follow your live vitals, ECG and alert history.',
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('New to MediSense?'),
              TextButton(
                onPressed: state.submitting
                    ? null
                    : () => context.go('/register'),
                child: const Text('Create an account'),
              ),
            ],
          ),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (authMessage != null) ...<Widget>[
                    InlineNotice(
                      message: authMessage,
                      tone: NoticeTone.info,
                      action: IconButton(
                        tooltip: 'Dismiss',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => context.read<AuthBloc>().add(
                          const AuthMessageCleared(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (state.error != null) ...<Widget>[
                    ErrorBanner(
                      message: state.error!,
                      onDismiss: () => context.read<LoginCubit>().clearError(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _email,
                    enabled: !state.submitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    autofillHints: const <String>[AutofillHints.username],
                    validator: validateEmail,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: 14),
                  PasswordField(
                    controller: _password,
                    enabled: !state.submitting,
                    validator: (String? value) {
                      if ((value ?? '').isEmpty) return 'Enter your password.';
                      return null;
                    },
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Sign in',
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
