import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/parameter_style.dart';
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
          appBar: AppBar(
            title: const Text('Alerts'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Mark all as read',
                onPressed: state.mutating || state.unreadCount == 0
                    ? null
                    : () => context.read<AlertsCubit>().markAllRead(),
                icon: const Icon(Icons.done_all),
              ),
              IconButton(
                tooltip: 'Alert thresholds',
                onPressed: () => context.push('/alerts/config'),
                icon: const Icon(Icons.tune),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AlertsState state) {
    if (state.status == AlertsStatus.loading && !state.hasAlerts) {
      return const LoadingView(message: 'Loading alerts…');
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
                  ? 'No unread alerts'
                  : 'No alerts yet',
              message: state.parameter == null
                  ? 'Alerts appear here as soon as a vital crosses its threshold.'
                  : 'No ${state.parameter!.label.toLowerCase()} alerts match this filter.',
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
                    state.loadingMore ? 'Loading…' : 'Load older alerts',
                  ),
                ),
              ),
          ],
          const SizedBox(height: 6),
          Center(
            child: Text(
              state.unreadCapped
                  ? '${state.unreadCount}+ unread'
                  : '${state.unreadCount} unread',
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
          tooltip: 'Filter by parameter',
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
                child: const Text('All parameters'),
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
                        style: theme.textTheme.labelLarge?.copyWith(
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
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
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
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (alert.direction != null) ...<Widget>[
                      const SizedBox(width: 8),
                      Text(
                        alert.direction!.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (unread)
                      Text(
                        'Tap to mark read',
                        style: theme.textTheme.labelSmall?.copyWith(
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
