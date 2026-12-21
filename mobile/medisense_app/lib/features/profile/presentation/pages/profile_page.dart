import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/user.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/confirm_dialog.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/notification_permission_card.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/passkey_setup_tile.dart';
import '../widgets/profile_account_card.dart';
import '../widgets/profile_hero_card.dart';
import '../widgets/profile_preference_tile.dart';
import '../widgets/profile_theme_card.dart';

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
          appBar: AppHeader(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            title: 'Profil',
            subtitle: 'Akun, tampilan & keamanan',
            actions: <Widget>[
              if (user != null)
                AppHeaderIconAction(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit profil',
                  size: 40,
                  iconSize: 18,
                  onTap: () => context.push('/profile/edit'),
                ),
            ],
          ),
          body: user == null
              ? const EmptyState(
                  icon: Icons.person_off_outlined,
                  title: 'Profil tidak tersedia',
                  message: 'Masuk kembali untuk melihat akun Anda.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                  children: <Widget>[
                    ProfileHeroCard(
                      user: user,
                      onEditTap: () => context.push('/profile/edit'),
                    ),
                    const SizedBox(height: 16),
                    if (state.error != null) ...<Widget>[
                      ErrorBanner(
                        message: state.error!,
                        onDismiss: () =>
                            context.read<ProfileCubit>().clearFeedback(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    ProfileAccountCard(
                      name: user.name,
                      email: user.email,
                      timezone: user.timezone,
                      createdAt: user.createdAt,
                      onEditTap: () => context.push('/profile/edit'),
                    ),
                    const SizedBox(height: 16),
                    const ProfileThemeCard(),
                    const SizedBox(height: 16),
                    const NotificationPermissionCard(),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Preferensi & Keamanan',
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Column(
                        children: <Widget>[
                          ProfilePreferenceTile(
                            icon: Icons.notifications_active_outlined,
                            iconBg: const Color(0xFFE0F2FE),
                            iconColor: const Color(0xFF005CAB),
                            title: 'Ambang peringatan',
                            subtitle: 'Pilih tanda vital yang memunculkan peringatan.',
                            onTap: () => context.push('/alerts/config'),
                          ),
                          const Divider(height: 16),
                          ProfilePreferenceTile(
                            icon: Icons.lock_outline,
                            iconBg: const Color(0xFFF0FDFA),
                            iconColor: const Color(0xFF0F8C7B),
                            title: user.hasPassword
                                ? 'Ubah kata sandi'
                                : 'Atur kata sandi',
                            subtitle: user.hasPassword
                                ? 'Anda akan keluar setelah mengubahnya.'
                                : 'Akun ini masuk dengan Google atau biometrik. Atur kata sandi lewat email.',
                            onTap: () => context.push(
                              user.hasPassword
                                  ? '/profile/password'
                                  : '/forgot-password',
                            ),
                          ),
                          const Divider(height: 16),
                          const PasskeySetupTile(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: () => _signOut(context),
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar'),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () => _signOut(context, allSessions: true),
                      icon: const Icon(Icons.devices_other),
                      label: const Text('Keluar dari semua perangkat'),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'MediSense · Pemantauan Kesehatan Pintar',
                        style: context.typography.meta,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _signOut(
    BuildContext context, {
    bool allSessions = false,
  }) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: allSessions ? 'Keluar dari semua perangkat?' : 'Keluar?',
      message: allSessions
          ? 'Semua perangkat yang masuk ke akun ini akan keluar, termasuk perangkat ini.'
          : 'Anda perlu masuk kembali untuk melihat data vital dan peringatan.',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    context.read<AuthBloc>().add(AuthLogoutRequested(allSessions: allSessions));
  }
}
