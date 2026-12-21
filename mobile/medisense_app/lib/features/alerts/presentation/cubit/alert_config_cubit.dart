import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../domain/alerts_repository.dart';

enum AlertConfigStatus { initial, loading, ready, error }

class AlertConfigState {
  const AlertConfigState({
    this.status = AlertConfigStatus.initial,
    this.configs = const <AlertConfig>[],
    this.saving = false,
    this.error,
    this.info,
  });

  final AlertConfigStatus status;
  final List<AlertConfig> configs;
  final bool saving;
  final String? error;
  final String? info;

  bool get isLoading => status == AlertConfigStatus.loading;

  bool get isReady => status == AlertConfigStatus.ready && configs.isNotEmpty;

  AlertConfig? configFor(AlertParameter parameter) {
    for (final AlertConfig config in configs) {
      if (config.parameter == parameter) return config;
    }
    return null;
  }

  /// `null` when every threshold pair is valid.
  String? get validationError {
    for (final AlertConfig config in configs) {
      final double? min = config.minValue;
      final double? max = config.maxValue;
      if (min != null && (min < 0 || min > 1000)) {
        return '${config.parameter.label} minimum must be between 0 and 1000.';
      }
      if (max != null && (max < 0 || max > 1000)) {
        return '${config.parameter.label} maximum must be between 0 and 1000.';
      }
      if (min != null && max != null && min > max) {
        return '${config.parameter.label} minimum cannot be greater than its maximum.';
      }
    }
    return null;
  }

  AlertConfigState copyWith({
    AlertConfigStatus? status,
    List<AlertConfig>? configs,
    bool? saving,
    String? error,
    bool clearError = false,
    String? info,
    bool clearInfo = false,
  }) {
    return AlertConfigState(
      status: status ?? this.status,
      configs: configs ?? this.configs,
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
      info: clearInfo ? null : (info ?? this.info),
    );
  }
}

class AlertConfigCubit extends Cubit<AlertConfigState> {
  AlertConfigCubit(this._repository) : super(const AlertConfigState());

  final AlertsRepository _repository;

  Map<AlertParameter, AlertConfig> _original = <AlertParameter, AlertConfig>{};
  int _loadToken = 0;

  Future<void> load() async {
    if (isClosed) return;
    final int token = ++_loadToken;
    _emit(state.copyWith(status: AlertConfigStatus.loading, clearError: true));
    try {
      final List<AlertConfig> configs = await _repository.configs();
      if (isClosed || token != _loadToken) return;
      _original = <AlertParameter, AlertConfig>{
        for (final AlertConfig config in configs) config.parameter: config,
      };
      _emit(
        state.copyWith(
          status: AlertConfigStatus.ready,
          configs: configs,
          clearError: true,
          clearInfo: true,
        ),
      );
    } on Object catch (error) {
      if (isClosed || token != _loadToken) return;
      _emit(
        state.copyWith(
          status: AlertConfigStatus.error,
          error: describeError(
            error,
            fallback: 'Could not load alert thresholds.',
          ),
        ),
      );
    }
  }

  void setEnabled(AlertParameter parameter, bool enabled) {
    _update(parameter, (AlertConfig config) {
      return config.copyWith(enabled: enabled);
    });
  }

  void setMinValue(AlertParameter parameter, double? value) {
    _update(parameter, (AlertConfig config) {
      return config.copyWith(minValue: value, clearMinValue: value == null);
    });
  }

  void setMaxValue(AlertParameter parameter, double? value) {
    _update(parameter, (AlertConfig config) {
      return config.copyWith(maxValue: value, clearMaxValue: value == null);
    });
  }

  void _update(
    AlertParameter parameter,
    AlertConfig Function(AlertConfig current) transform,
  ) {
    final int index = state.configs.indexWhere(
      (AlertConfig config) => config.parameter == parameter,
    );
    if (index < 0) return;
    if (isClosed) return;
    final List<AlertConfig> updated = List<AlertConfig>.of(state.configs);
    updated[index] = transform(updated[index]);
    _emit(state.copyWith(configs: updated, clearError: true, clearInfo: true));
  }

  Future<bool> save() async {
    if (isClosed || state.saving || !state.isReady) return false;
    final String? invalid = state.validationError;
    if (invalid != null) {
      _emit(state.copyWith(error: invalid));
      return false;
    }

    _emit(state.copyWith(saving: true, clearError: true, clearInfo: true));
    try {
      final List<AlertConfig> saved = await _repository.updateConfigs(
        state.configs,
      );
      if (isClosed) return true;
      _original = <AlertParameter, AlertConfig>{
        for (final AlertConfig config in saved) config.parameter: config,
      };
      _emit(
        state.copyWith(
          status: AlertConfigStatus.ready,
          configs: saved.isEmpty ? state.configs : saved,
          saving: false,
          info: 'Alert thresholds saved.',
        ),
      );
      return true;
    } on Object catch (error) {
      if (isClosed) return false;
      _emit(
        state.copyWith(
          saving: false,
          error: describeError(
            error,
            fallback: 'Could not save alert thresholds.',
          ),
        ),
      );
      return false;
    }
  }

  void reset() {
    if (isClosed || _original.isEmpty) return;
    _emit(
      state.copyWith(
        configs: AlertParameter.values
            .where(
              (AlertParameter parameter) => _original.containsKey(parameter),
            )
            .map((AlertParameter parameter) => _original[parameter]!)
            .toList(growable: false),
        clearError: true,
        clearInfo: true,
      ),
    );
  }

  void clearFeedback() {
    if (isClosed || (state.error == null && state.info == null)) return;
    _emit(state.copyWith(clearError: true, clearInfo: true));
  }

  void _emit(AlertConfigState next) {
    if (!isClosed) emit(next);
  }
}
