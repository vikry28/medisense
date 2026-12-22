import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/models/alert.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../domain/alerts_repository.dart';

enum AlertsStatus { initial, loading, ready, error }

enum AlertsFilter {
  all('All'),
  unread('Unread');

  const AlertsFilter(this.label);

  final String label;

  AlertStatus? get wire =>
      this == AlertsFilter.unread ? AlertStatus.unread : null;
}

class AlertsState {
  const AlertsState({
    this.status = AlertsStatus.initial,
    this.alerts = const <AlertModel>[],
    this.filter = AlertsFilter.all,
    this.parameter,
    this.hasMore = false,
    this.nextCursor,
    this.loadingMore = false,
    this.unreadCount = 0,
    this.unreadCapped = false,
    this.mutating = false,
    this.error,
  });

  final AlertsStatus status;
  final List<AlertModel> alerts;
  final AlertsFilter filter;
  final AlertParameter? parameter;
  final bool hasMore;
  final String? nextCursor;
  final bool loadingMore;
  final int unreadCount;
  final bool unreadCapped;
  final bool mutating;
  final String? error;

  bool get hasAlerts => alerts.isNotEmpty;

  bool get isEmpty => status == AlertsStatus.ready && alerts.isEmpty;

  AlertsState copyWith({
    AlertsStatus? status,
    List<AlertModel>? alerts,
    AlertsFilter? filter,
    AlertParameter? parameter,
    bool clearParameter = false,
    bool? hasMore,
    String? nextCursor,
    bool clearCursor = false,
    bool? loadingMore,
    int? unreadCount,
    bool? unreadCapped,
    bool? mutating,
    String? error,
    bool clearError = false,
  }) {
    return AlertsState(
      status: status ?? this.status,
      alerts: alerts ?? this.alerts,
      filter: filter ?? this.filter,
      parameter: clearParameter ? null : (parameter ?? this.parameter),
      hasMore: hasMore ?? this.hasMore,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      loadingMore: loadingMore ?? this.loadingMore,
      unreadCount: unreadCount ?? this.unreadCount,
      unreadCapped: unreadCapped ?? this.unreadCapped,
      mutating: mutating ?? this.mutating,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Owns the alert inbox and the unread badge shown on the shell.
class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit(this._repository) : super(const AlertsState()) {
    _liveSubscription = _repository.liveAlerts.listen(_onLiveAlert);
  }

  final AlertsRepository _repository;
  late final StreamSubscription<AlertModel> _liveSubscription;
  int _loadToken = 0;

  Future<void> load() async {
    if (isClosed) return;
    final int token = ++_loadToken;
    _emit(state.copyWith(status: AlertsStatus.loading, clearError: true));
    try {
      final PageResult<AlertModel> page = await _repository.list(
        status: state.filter.wire,
        parameter: state.parameter,
        limit: AppConfig.pageSize,
      );
      if (isClosed || token != _loadToken) return;
      final int unread = state.filter == AlertsFilter.unread
          ? page.items.where((AlertModel alert) => alert.isUnread).length
          : state.unreadCount;
      _emit(
        state.copyWith(
          status: AlertsStatus.ready,
          alerts: page.items,
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          clearCursor: page.nextCursor == null,
          unreadCount: unread,
          clearError: true,
        ),
      );
    } on Object catch (error) {
      if (isClosed || token != _loadToken) return;
      _emit(
        state.copyWith(
          status: state.alerts.isEmpty
              ? AlertsStatus.error
              : AlertsStatus.ready,
          error: describeError(error, fallback: 'Could not load alerts.'),
        ),
      );
    }
  }

  Future<void> refresh() => load();

  /// Fetches the first page of unread alerts to seed the badge. The API has no
  /// aggregate count, so the badge is capped at one page (`50+`).
  Future<void> syncUnreadCount() async {
    try {
      final PageResult<AlertModel> page = await _repository.list(
        status: AlertStatus.unread,
        limit: AppConfig.pageSize,
      );
      if (isClosed) return;
      _emit(
        state.copyWith(
          unreadCount: page.items.length,
          unreadCapped: page.hasMore || page.items.length >= AppConfig.pageSize,
        ),
      );
    } on Object {
      // A failed badge refresh must not disturb the inbox.
    }
  }

  Future<void> loadMore() async {
    if (isClosed ||
        !state.hasMore ||
        state.loadingMore ||
        state.nextCursor == null ||
        state.status == AlertsStatus.loading) {
      return;
    }
    final int token = _loadToken;
    final AlertsFilter filter = state.filter;
    final AlertParameter? parameter = state.parameter;
    _emit(state.copyWith(loadingMore: true, clearError: true));
    try {
      final PageResult<AlertModel> page = await _repository.list(
        status: filter.wire,
        parameter: parameter,
        cursor: state.nextCursor,
        limit: AppConfig.pageSize,
      );
      if (isClosed || token != _loadToken || state.filter != filter) return;
      final Set<String> seen = state.alerts
          .map((AlertModel alert) => alert.id)
          .toSet();
      final List<AlertModel> merged = <AlertModel>[
        ...state.alerts,
        ...page.items.where((AlertModel alert) => seen.add(alert.id)),
      ];
      _emit(
        state.copyWith(
          alerts: merged,
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          clearCursor: page.nextCursor == null,
          loadingMore: false,
        ),
      );
    } on Object catch (error) {
      if (isClosed || token != _loadToken) return;
      _emit(
        state.copyWith(
          loadingMore: false,
          error: describeError(error, fallback: 'Could not load more alerts.'),
        ),
      );
    }
  }

  Future<void> setFilter(AlertsFilter filter) async {
    if (isClosed || filter == state.filter) return;
    _emit(state.copyWith(filter: filter, clearError: true));
    await load();
  }

  Future<void> setParameter(AlertParameter? parameter) async {
    if (isClosed || parameter == state.parameter) return;
    _emit(
      state.copyWith(
        parameter: parameter,
        clearParameter: parameter == null,
        clearError: true,
      ),
    );
    await load();
  }

  Future<void> markRead(String alertId) async {
    final int index = state.alerts.indexWhere(
      (AlertModel alert) => alert.id == alertId,
    );
    if (index < 0) return;
    final AlertModel target = state.alerts[index];
    if (!target.isUnread) return;

    final List<AlertModel> previous = state.alerts;
    final int previousUnread = state.unreadCount;
    final List<AlertModel> updated = List<AlertModel>.of(previous);
    updated[index] = target.copyWith(
      status: AlertStatus.read,
      readAt: DateTime.now().toUtc(),
    );
    if (isClosed) return;
    _emit(
      state.copyWith(
        alerts: updated,
        unreadCount: math.max(0, previousUnread - 1),
      ),
    );

    try {
      final AlertModel saved = await _repository.markRead(alertId);
      if (isClosed) return;
      final int current = state.alerts.indexWhere(
        (AlertModel alert) => alert.id == alertId,
      );
      if (current >= 0) {
        final List<AlertModel> synced = List<AlertModel>.of(state.alerts);
        synced[current] = saved;
        _emit(state.copyWith(alerts: synced));
      }
    } on Object catch (error) {
      if (isClosed) return;
      _emit(
        state.copyWith(
          alerts: previous,
          unreadCount: previousUnread,
          error: describeError(error, fallback: 'Could not update the alert.'),
        ),
      );
    }
  }

  Future<void> markAllRead() async {
    if (isClosed || state.unreadCount == 0 || state.mutating) return;
    _emit(state.copyWith(mutating: true, clearError: true));
    try {
      await _repository.markAllRead();
      if (isClosed) return;
      final DateTime now = DateTime.now().toUtc();
      _emit(
        state.copyWith(
          alerts: state.alerts
              .map(
                (AlertModel alert) => alert.isUnread
                    ? alert.copyWith(status: AlertStatus.read, readAt: now)
                    : alert,
              )
              .toList(growable: false),
          unreadCount: 0,
          unreadCapped: false,
          mutating: false,
        ),
      );
    } on Object catch (error) {
      if (isClosed) return;
      _emit(
        state.copyWith(
          mutating: false,
          error: describeError(error, fallback: 'Could not update alerts.'),
        ),
      );
    }
  }

  void clearError() {
    if (isClosed || state.error == null) return;
    _emit(state.copyWith(clearError: true));
  }

  /// Drops the inbox and badge when the signed-in user changes.
  void reset() {
    if (isClosed) return;
    _loadToken++;
    _emit(const AlertsState());
  }

  void _onLiveAlert(AlertModel alert) {
    if (isClosed) return;
    final bool duplicate = state.alerts.any(
      (AlertModel existing) => existing.id == alert.id,
    );
    if (duplicate) return;

    final int unread = alert.isUnread
        ? state.unreadCount + 1
        : state.unreadCount;
    final bool matchesFilter =
        (state.filter == AlertsFilter.all || alert.isUnread) &&
        (state.parameter == null || state.parameter == alert.parameter);

    _emit(
      state.copyWith(
        status: AlertsStatus.ready,
        alerts: matchesFilter
            ? <AlertModel>[alert, ...state.alerts]
            : state.alerts,
        unreadCount: unread,
      ),
    );
  }

  void _emit(AlertsState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    await _liveSubscription.cancel();
    return super.close();
  }
}
