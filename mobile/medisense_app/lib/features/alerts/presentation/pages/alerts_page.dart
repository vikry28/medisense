import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../cubit/alerts_cubit.dart';
import '../widgets/alert_list_card.dart';
import '../widgets/alerts_filter_row.dart';
import '../widgets/smart_alert_triage_card.dart';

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
          AlertsFilterRow(state: state),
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
            SmartAlertTriageCard(
              key: ValueKey<String>(state.alerts.first.id),
              alert: state.alerts.first,
            ),
            const SizedBox(height: 12),
            for (final AlertModel alert in state.alerts) ...<Widget>[
              AlertListCard(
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

