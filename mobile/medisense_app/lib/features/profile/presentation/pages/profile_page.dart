import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/user.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/theme_cubit.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/confirm_dialog.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/ui/widgets/notification_permission_card.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../cubit/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (BuildContext context) => getIt<ProfileCubit>(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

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

  @override
  Widget build(BuildContext context) {
    final User? authUser = context.watch<AuthBloc>().state.user;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (ProfileState previous, ProfileState current) {
        return current.info != null && current.info != previous.info;
      },
      listener: (BuildContext context, ProfileState state) {
        if (state.info == null) return;
        showAppSnackBar(context, state.info!);
        context.read<ProfileCubit>().clearFeedback();
      },
      builder: (BuildContext context, ProfileState state) {
        final User? user = state.user ?? authUser;

        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: user == null
              ? const EmptyState(
                  icon: Icons.person_off_outlined,
                  title: 'Profile unavailable',
                  message: 'Sign in again to view your account.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  children: <Widget>[
                    _ProfileHeader(user: user),
                    const SizedBox(height: 16),
                    if (state.error != null) ...<Widget>[
                      ErrorBanner(
                        message: state.error!,
                        onDismiss: () =>
                            context.read<ProfileCubit>().clearFeedback(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    SectionCard(
                      title: 'Account',
                      child: Column(
                        children: <Widget>[
                          InfoRow(
                            label: 'Full name',
                            value: user.name,
                            icon: Icons.person_outline,
                          ),
                          InfoRow(
                            label: 'Email',
                            value: user.email,
                            icon: Icons.alternate_email,
                          ),
                          InfoRow(
                            label: 'Timezone',
                            value: user.timezone,
                            icon: Icons.public,
                          ),
                          InfoRow(
                            label: 'Member since',
                            value: formatDateTime(user.createdAt),
                            icon: Icons.event_available_outlined,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: state.saving
                                      ? null
                                      : () => _editName(context, user),
                                  icon: const Icon(
                                    Icons.drive_file_rename_outline,
                                  ),
                                  label: const Text('Edit name'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: state.saving
                                      ? null
                                      : () => _pickTimezone(context, user),
                                  icon: const Icon(Icons.public),
                                  label: const Text('Timezone'),
                                ),
                              ),
                            ],
                          ),
                          if (state.saving) ...<Widget>[
                            const SizedBox(height: 12),
                            const LinearProgressIndicator(minHeight: 3),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _ThemeCard(),
                    const SizedBox(height: 16),
                    const NotificationPermissionCard(),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Preferences',
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            leading: const Icon(
                              Icons.notifications_active_outlined,
                            ),
                            title: const Text('Alert thresholds'),
                            subtitle: const Text(
                              'Choose which vitals raise alerts.',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/alerts/config'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.lock_outline),
                            title: const Text('Change password'),
                            subtitle: const Text(
                              'You will be signed out after changing it.',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/profile/password'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: () => _signOut(context),
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign out'),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () => _signOut(context, allSessions: true),
                      icon: const Icon(Icons.devices_other),
                      label: const Text('Sign out of all devices'),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'MediSense · Smart Health Monitoring',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _editName(BuildContext context, User user) async {
    final TextEditingController controller = TextEditingController(
      text: user.name,
    );
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit name'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              validator: validateName,
              onFieldSubmitted: (_) {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text.trim());
                }
              },
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text.trim());
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (name == null || !context.mounted) return;
    if (name == user.name) return;

    final bool ok = await context.read<ProfileCubit>().update(name: name);
    if (!context.mounted || ok) return;
    showAppSnackBar(context, 'Could not update your name.', isError: true);
  }

  Future<void> _pickTimezone(BuildContext context, User user) async {
    final List<String> zones = <String>[
      ..._timezones,
      if (!_timezones.contains(user.timezone)) user.timezone,
    ];

    final String? timezone = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return SimpleDialog(
          title: const Text('Timezone'),
          children: <Widget>[
            for (final String zone in zones)
              SimpleDialogOption(
                onPressed: () => Navigator.of(dialogContext).pop(zone),
                child: Row(
                  children: <Widget>[
                    Icon(
                      zone == user.timezone
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: Theme.of(dialogContext).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(zone)),
                  ],
                ),
              ),
          ],
        );
      },
    );
    if (timezone == null || !context.mounted || timezone == user.timezone) {
      return;
    }

    final bool ok = await context.read<ProfileCubit>().update(
      timezone: timezone,
    );
    if (!context.mounted || ok) return;
    showAppSnackBar(context, 'Could not update your timezone.', isError: true);
  }

  Future<void> _signOut(
    BuildContext context, {
    bool allSessions = false,
  }) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: allSessions ? 'Sign out everywhere?' : 'Sign out?',
      message: allSessions
          ? 'Every device signed in to this account will be signed out, including this one.'
          : 'You will need to sign in again to stream vitals and view alerts.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    context.read<AuthBloc>().add(AuthLogoutRequested(allSessions: allSessions));
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color accent = AppColors.adaptive(theme.brightness, AppColors.brand);

    return SectionCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  accent,
                  AppColors.adaptive(theme.brightness, AppColors.ecg),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                user.initials,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 3),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    StatusPill(
                      label: user.role,
                      tone: StatusTone.info,
                      dense: true,
                      icon: Icons.shield_outlined,
                    ),
                    StatusPill(
                      label: user.emailVerified ? 'Verified' : 'Unverified',
                      tone: user.emailVerified
                          ? StatusTone.positive
                          : StatusTone.warning,
                      dense: true,
                      icon: user.emailVerified
                          ? Icons.verified_outlined
                          : Icons.mark_email_unread_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard();

  @override
  Widget build(BuildContext context) {
    final ThemeCubit cubit = context.read<ThemeCubit>();

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (BuildContext context, ThemeMode mode) {
        return SectionCard(
          title: 'Appearance',
          subtitle: 'Choose how MediSense looks on this device.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final (ThemeMode value, String label, IconData icon)
                  in <(ThemeMode, String, IconData)>[
                    (
                      ThemeMode.system,
                      'System',
                      Icons.brightness_auto_outlined,
                    ),
                    (ThemeMode.light, 'Light', Icons.light_mode_outlined),
                    (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
                  ])
                ChoiceChip(
                  avatar: Icon(
                    icon,
                    size: 16,
                    color: mode == value
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  label: Text(label),
                  selected: mode == value,
                  onSelected: (_) => cubit.setMode(value),
                ),
            ],
          ),
        );
      },
    );
  }
}
