import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../cubit/change_password_cubit.dart';
import '../widgets/change_password_form.dart';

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
            message:
                'Kata sandi diperbarui. Masuk dengan kata sandi baru Anda.',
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
            child: ChangePasswordForm(
              formKey: _formKey,
              currentController: _current,
              nextController: _next,
              confirmController: _confirm,
              state: state,
              onSubmit: _submit,
            ),
          ),
        );
      },
    );
  }
}
