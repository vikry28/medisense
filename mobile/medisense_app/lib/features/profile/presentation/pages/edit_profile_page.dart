import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/user.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../cubit/profile_cubit.dart';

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
  static const List<String> _timezones = <String>[
    'UTC',
    'Asia/Jakarta',
    'Asia/Makassar',
    'Asia/Jayapura',
    'Asia/Singapore',
    'Asia/Kuala_Lumpur',
    'Asia/Bangkok',
    'Asia/Tokyo',
    'Asia/Kolkata',
    'Australia/Sydney',
    'Europe/London',
    'Europe/Berlin',
    'America/New_York',
    'America/Chicago',
    'America/Los_Angeles',
  ];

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
    final String current = _timezoneController.text.trim();
    final List<String> zones = <String>[
      ..._timezones,
      if (current.isNotEmpty && !_timezones.contains(current)) current,
    ];

    final String? selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final ThemeData theme = Theme.of(sheetContext);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.65,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Text(
                    'Pilih Zona Waktu',
                    style: sheetContext.typography.sectionTitle,
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: zones.length,
                    itemBuilder: (BuildContext itemContext, int index) {
                      final String zone = zones[index];
                      final bool active = zone == current;
                      return ListTile(
                        leading: Icon(
                          active
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: active
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        title: Text(
                          zone,
                          style: sheetContext.typography.cardTitle.copyWith(
                            fontSize: 14,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: active
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(zone),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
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
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground(brightness),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.cardBorder(brightness),
                            ),
                            boxShadow: brightness == Brightness.light
                                ? const <BoxShadow>[
                                    BoxShadow(
                                      color: Color(0x0A0F172A),
                                      blurRadius: 24,
                                      offset: Offset(0, 6),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                'Informasi Pribadi',
                                style: context.typography.sectionTitle,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Nama akan ditampilkan di dashboard dan laporan.',
                                style: context.typography.cardSubtitle,
                              ),
                              const SizedBox(height: 18),
                              AppTextField(
                                controller: _nameController,
                                label: 'Nama lengkap',
                                hint: 'Masukkan nama lengkap',
                                prefixIcon: Icons.person_outline,
                                enabled: !state.saving,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                validator: validateName,
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                controller: _emailController,
                                label: 'Alamat email',
                                prefixIcon: Icons.alternate_email,
                                enabled: false,
                                helperText: 'Email terhubung dengan akun dan tidak dapat diubah.',
                              ),
                              const SizedBox(height: 16),
                              GestureDetector(
                                onTap: state.saving ? null : _pickTimezone,
                                child: AbsorbPointer(
                                  child: AppTextField(
                                    controller: _timezoneController,
                                    label: 'Zona waktu',
                                    hint: 'Pilih zona waktu',
                                    prefixIcon: Icons.public,
                                    enabled: !state.saving,
                                    suffixIcon: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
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
