import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/user.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/timezone_picker_sheet.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (BuildContext context) => getIt<ProfileCubit>(),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _timezoneController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _timezoneController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final User? user = context.read<AuthBloc>().state.user;
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _timezoneController.text = user.timezone;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _timezoneController.dispose();
    super.dispose();
  }

  Future<void> _pickTimezone() async {
    final String? selected = await showTimezonePickerSheet(
      context,
      current: _timezoneController.text.trim(),
    );

    if (selected != null && mounted) {
      setState(() => _timezoneController.text = selected);
    }
  }

  Future<void> _submit(User user) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String nextName = _nameController.text.trim();
    final String nextTimezone = _timezoneController.text.trim();
    final bool nameChanged = nextName != user.name;
    final bool timezoneChanged = nextTimezone != user.timezone;

    if (!nameChanged && !timezoneChanged) {
      showAppSnackBar(context, 'Tidak ada perubahan untuk disimpan.');
      return;
    }

    final bool ok = await context.read<ProfileCubit>().update(
      name: nameChanged ? nextName : null,
      timezone: timezoneChanged ? nextTimezone : null,
    );
    if (!mounted || !ok) return;

    showAppSnackBar(context, 'Profil berhasil diperbarui.');
    await Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final User? authUser = context.watch<AuthBloc>().state.user;

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (BuildContext context, ProfileState state) {
        final User? user = state.user ?? authUser;

        return Scaffold(
          appBar: AppHeader(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            leading: AppHeaderIconAction(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Kembali',
              size: 40,
              iconSize: 18,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            title: 'Edit Profil',
            subtitle: 'Perbarui informasi akun Anda',
          ),
          body: user == null
              ? const EmptyState(
                  icon: Icons.person_off_outlined,
                  title: 'Profil tidak tersedia',
                  message: 'Masuk kembali untuk mengedit profil Anda.',
                )
              : SafeArea(
                  top: false,
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      children: <Widget>[
                        if (state.error != null) ...<Widget>[
                          ErrorBanner(
                            message: state.error!,
                            onDismiss: () =>
                                context.read<ProfileCubit>().clearFeedback(),
                          ),
                          const SizedBox(height: 16),
                        ],
                        ProfileInfoCard(
                          nameController: _nameController,
                          emailController: _emailController,
                          timezoneController: _timezoneController,
                          saving: state.saving,
                          onPickTimezone: _pickTimezone,
                        ),
                        const SizedBox(height: 22),
                        PrimaryButton(
                          label: 'Simpan perubahan',
                          icon: Icons.check_circle_outline_rounded,
                          loading: state.saving,
                          onPressed: () => _submit(user),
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
