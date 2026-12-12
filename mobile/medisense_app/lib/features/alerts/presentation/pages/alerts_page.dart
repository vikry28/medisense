import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/parameter_style.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/utils/formatters.dart';
import '../cubit/alerts_cubit.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final AlertsCubit cubit = context.read<AlertsCubit>();
      if (cubit.state.status == AlertsStatus.initial) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlertsCubit, AlertsState>(
      builder: (BuildContext context, AlertsState state) {
        return Scaffold(
          appBar: AppHeader(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            leading: context.canPop()
                ? AppHeaderIconAction(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Kembali',
                    size: 40,
                    iconSize: 18,
                    onTap: () => context.pop(),
                  )
                : null,
            title: 'Peringatan',
            subtitle: 'Notifikasi & ambang batas',
            actions: <Widget>[
              AppHeaderIconAction(
                icon: Icons.done_all,
                tooltip: 'Tandai semua sudah dibaca',
                size: 40,
                iconSize: 18,
                onTap: state.mutating || state.unreadCount == 0
                    ? () {}
                    : () => context.read<AlertsCubit>().markAllRead(),
              ),
              AppHeaderIconAction(
                icon: Icons.tune,
                tooltip: 'Alert thresholds',
                size: 40,
                iconSize: 18,
                onTap: () => context.push('/alerts/config'),
              ),
            ],
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AlertsState state) {
    if (state.status == AlertsStatus.loading && !state.hasAlerts) {
      return const LoadingView(message: 'Memuat peringatan…');
    }

    final ThemeData theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => context.read<AlertsCubit>().refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          _FilterRow(state: state),
          const SizedBox(height: 12),
          if (state.error != null) ...<Widget>[
            ErrorBanner(
              message: state.error!,
              onDismiss: () => context.read<AlertsCubit>().clearError(),
              onRetry: () => context.read<AlertsCubit>().refresh(),
            ),
            const SizedBox(height: 12),
          ],
          if (state.isEmpty)
            EmptyState(
              icon: state.filter == AlertsFilter.unread
                  ? Icons.mark_email_read_outlined
                  : Icons.notifications_none_outlined,
              title: state.filter == AlertsFilter.unread
                  ? 'Tidak ada peringatan belum dibaca'
                  : 'Belum ada peringatan',
              message: state.parameter == null
                  ? 'Peringatan muncul di sini begitu tanda vital melewati ambangnya.'
                  : 'Tidak ada peringatan ${state.parameter!.label.toLowerCase()} yang cocok dengan filter ini.',
            )
          else ...<Widget>[
            for (final AlertModel alert in state.alerts) ...<Widget>[
              _AlertCard(
                alert: alert,
                onTap: alert.isUnread
                    ? () => context.read<AlertsCubit>().markRead(alert.id)
                    : null,
              ),
              const SizedBox(height: 10),
            ],
            if (state.hasMore)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: OutlinedButton.icon(
                  onPressed: state.loadingMore
                      ? null
                      : () => context.read<AlertsCubit>().loadMore(),
                  icon: state.loadingMore
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.expand_more),
                  label: Text(
                    state.loadingMore ? 'Memuat…' : 'Muat peringatan lama',
                  ),
                ),
              ),
          ],
          const SizedBox(height: 6),
          Center(
            child: Text(
              state.unreadCapped
                  ? '${state.unreadCount}+ belum dibaca'
                  : '${state.unreadCount} belum dibaca',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.state});

  final AlertsState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final AlertsFilter filter in AlertsFilter.values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter.label),
              selected: state.filter == filter,
              onSelected: (_) => context.read<AlertsCubit>().setFilter(filter),
            ),
          ),
        const Spacer(),
        PopupMenuButton<AlertParameter?>(
          tooltip: 'Saring berdasarkan parameter',
          icon: Icon(
            state.parameter == null
                ? Icons.filter_alt_outlined
                : Icons.filter_alt,
          ),
          onSelected: (AlertParameter? parameter) =>
              context.read<AlertsCubit>().setParameter(parameter),
          itemBuilder: (BuildContext context) {
            return <PopupMenuEntry<AlertParameter?>>[
              CheckedPopupMenuItem<AlertParameter?>(
                value: null,
                checked: state.parameter == null,
                child: const Text('Semua parameter'),
              ),
              for (final AlertParameter parameter in AlertParameter.values)
                CheckedPopupMenuItem<AlertParameter?>(
                  value: parameter,
                  checked: state.parameter == parameter,
                  child: Text(parameter.label),
                ),
            ];
          },
        ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, this.onTap});

  final AlertModel alert;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = AppColors.adaptive(
      theme.brightness,
      alert.parameter.color,
    );
    final bool unread = alert.isUnread;

    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(alert.parameter.icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        alert.parameter.label,
                        style: context.typography.cardTitle.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  alert.message,
                  style: context.typography.cardSubtitle.copyWith(
                    fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.schedule,
                      size: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      relativeTime(alert.createdAt),
                      style: context.typography.meta,
                    ),
                    if (alert.direction != null) ...<Widget>[
                      const SizedBox(width: 8),
                      Text(
                        alert.direction!.label,
                        style: context.typography.meta,
                      ),
                    ],
                    const Spacer(),
                    if (unread)
                      Text(
                        'Ketuk untuk tandai dibaca',
                        style: context.typography.badge.copyWith(
                          color: theme.colorScheme.primary,
                        ),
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
