import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/logging/app_exception.dart';
import '../../../../core/models/user.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/theme_cubit.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/confirm_dialog.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/ui/widgets/notification_permission_card.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/domain/auth_repository.dart';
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
                    _ProfileHeroCard(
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
                    _ModernCard(
                      title: 'Informasi Akun',
                      trailing: TextButton.icon(
                        onPressed: () => context.push('/profile/edit'),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Ubah'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          InfoRow(
                            label: 'Nama lengkap',
                            value: user.name,
                            icon: Icons.person_outline,
                          ),
                          InfoRow(
                            label: 'Email',
                            value: user.email,
                            icon: Icons.alternate_email,
                          ),
                          InfoRow(
                            label: 'Zona waktu',
                            value: user.timezone,
                            icon: Icons.public,
                          ),
                          InfoRow(
                            label: 'Bergabung sejak',
                            value: formatDateTime(user.createdAt),
                            icon: Icons.event_available_outlined,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _ThemeCard(),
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
                          _PreferenceTile(
                            icon: Icons.notifications_active_outlined,
                            iconBg: const Color(0xFFE0F2FE),
                            iconColor: const Color(0xFF005CAB),
                            title: 'Ambang peringatan',
                            subtitle:
                                'Pilih tanda vital yang memunculkan peringatan.',
                            onTap: () => context.push('/alerts/config'),
                          ),
                          const Divider(height: 16),
                          _PreferenceTile(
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
                          const _PasskeySetupTile(),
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

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.user,
    required this.onEditTap,
  });

  final User user;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final Color accent = AppColors.adaptive(brightness, AppColors.brand);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(brightness),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder(brightness)),
        boxShadow: brightness == Brightness.light
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0F172A14),
                  blurRadius: 24,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      accent,
                      AppColors.adaptive(brightness, AppColors.ecg),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    user.initials,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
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
                      style: context.typography.heroCardTitle,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.greetingSubtitle,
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
                          label: user.emailVerified
                              ? 'Terverifikasi'
                              : 'Belum terverifikasi',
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
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onEditTap,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit Profil'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernCard extends StatelessWidget {
  const _ModernCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(brightness),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder(brightness)),
        boxShadow: brightness == Brightness.light
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(title, style: context.typography.sectionTitle),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? iconColor.withValues(alpha: 0.18)
                    : iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: AppColors.adaptive(theme.brightness, iconColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: context.typography.cardTitle),
                  const SizedBox(height: 2),
                  Text(subtitle, style: context.typography.cardSubtitle),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _PasskeySetupTile extends StatefulWidget {
  const _PasskeySetupTile();

  @override
  State<_PasskeySetupTile> createState() => _PasskeySetupTileState();
}

class _PasskeySetupTileState extends State<_PasskeySetupTile> {
  bool _busy = false;

  Future<void> _enable() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await getIt<AuthRepository>().registerPasskey(name: 'Perangkat ini');
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Login biometrik aktif. Gunakan tombol Biometrik saat masuk.',
      );
    } on AppException catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, _messageFor(error), isError: true);
    } on Object {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Aktivasi biometrik gagal. Coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _messageFor(AppException error) {
    switch (error.code) {
      case 'AUTH_PASSKEY_CANCELLED':
        return 'Aktivasi biometrik dibatalkan.';
      case 'AUTH_PASSKEY_ALREADY_REGISTERED':
        return 'Biometrik untuk akun ini sudah aktif di perangkat ini.';
      case 'AUTH_PASSKEY_NOT_CONFIGURED':
        return 'Login biometrik belum dikonfigurasi di server.';
      case 'AUTH_PASSKEY_UNAVAILABLE':
      case 'AUTH_PASSKEY_NO_CREDENTIAL':
      case 'AUTH_PASSKEY_FAILED':
        return error.message.isNotEmpty
            ? error.message
            : 'Aktivasi biometrik gagal. Coba lagi.';
      default:
        return error.userMessage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: _busy ? null : _enable,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2878D0).withValues(alpha: 0.18)
                    : const Color(0xFFE8F1FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.fingerprint,
                size: 20,
                color: AppColors.adaptive(
                  theme.brightness,
                  const Color(0xFF2878D0),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Login biometrik', style: context.typography.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    _busy
                        ? 'Membuka verifikasi biometrik...'
                        : 'Aktifkan sidik jari atau wajah untuk masuk lebih cepat.',
                    style: context.typography.cardSubtitle,
                  ),
                ],
              ),
            ),
            if (_busy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard();

  @override
  Widget build(BuildContext context) {
    final ThemeCubit cubit = context.read<ThemeCubit>();
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (BuildContext context, ThemeMode mode) {
        return SectionCard(
          title: 'Tampilan',
          subtitle: 'Pilih tema MediSense di perangkat ini.',
          child: Row(
            children: <Widget>[
              for (final (ThemeMode value, String label, IconData icon)
                  in <(ThemeMode, String, IconData)>[
                    (
                      ThemeMode.system,
                      'Sistem',
                      Icons.brightness_auto_outlined,
                    ),
                    (ThemeMode.light, 'Terang', Icons.light_mode_outlined),
                    (ThemeMode.dark, 'Gelap', Icons.dark_mode_outlined),
                  ])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: value == ThemeMode.dark ? 0 : 8,
                    ),
                    child: InkWell(
                      onTap: () => cubit.setMode(value),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: mode == value
                              ? theme.colorScheme.primaryContainer
                              : AppColors.subtleSurface(theme.brightness),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: mode == value
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              icon,
                              size: 20,
                              color: mode == value
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              style: context.typography.badge.copyWith(
                                color: mode == value
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
