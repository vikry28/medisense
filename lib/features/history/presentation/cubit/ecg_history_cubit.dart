import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/ecg.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../ecg/domain/ecg_repository.dart';

enum EcgWindowPreset {
  tenSeconds('10 s', 10),
  thirtySeconds('30 s', 30),
  twoMinutes('2 min', 120);

  const EcgWindowPreset(this.label, this.seconds);

  final String label;
  final int seconds;
}

enum EcgHistoryStatus { initial, loading, ready, error }

class EcgHistoryState {
  const EcgHistoryState({
    this.status = EcgHistoryStatus.initial,
    this.preset = EcgWindowPreset.thirtySeconds,
    this.window,
    this.error,
  });

  final EcgHistoryStatus status;
  final EcgWindowPreset preset;
  final EcgWindow? window;
  final String? error;

  bool get isLoading => status == EcgHistoryStatus.loading;

  bool get isEmpty =>
      status == EcgHistoryStatus.ready &&
      (window == null || window!.samples.isEmpty);

  EcgHistoryState copyWith({
    EcgHistoryStatus? status,
    EcgWindowPreset? preset,
    EcgWindow? window,
    bool clearWindow = false,
    String? error,
    bool clearError = false,
  }) {
    return EcgHistoryState(
      status: status ?? this.status,
      preset: preset ?? this.preset,
      window: clearWindow ? null : (window ?? this.window),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class EcgHistoryCubit extends Cubit<EcgHistoryState> {
  EcgHistoryCubit(this._repository) : super(const EcgHistoryState());

  final EcgRepository _repository;
  String? _deviceId;
  int _loadToken = 0;

  Future<void> load({String? deviceId}) async {
    if (isClosed) return;
    _deviceId = deviceId;
    final int token = ++_loadToken;
    final EcgWindowPreset preset = state.preset;
    emit(state.copyWith(status: EcgHistoryStatus.loading, clearError: true));

    final DateTime to = DateTime.now().toUtc();
    final DateTime from = to.subtract(Duration(seconds: preset.seconds));

    try {
      final EcgWindow window = await _repository.window(
        deviceId: deviceId,
        from: from,
        to: to,
        limit: preset.seconds,
        maxPoints: math.min(5000, preset.seconds * 250),
      );
      if (isClosed ||
          token != _loadToken ||
          preset != state.preset ||
          deviceId != _deviceId) {
        return;
      }
      emit(
        state.copyWith(
          status: EcgHistoryStatus.ready,
          window: window,
          clearError: true,
        ),
      );
    } on Object catch (error) {
      if (isClosed ||
          token != _loadToken ||
          preset != state.preset ||
          deviceId != _deviceId) {
        return;
      }
      emit(
        state.copyWith(
          status: EcgHistoryStatus.error,
          error: describeError(
            error,
            fallback: 'Could not load the ECG trace.',
          ),
        ),
      );
    }
  }

  Future<void> refresh() => load(deviceId: _deviceId);

  Future<void> setPreset(EcgWindowPreset preset) async {
    if (isClosed || preset == state.preset) return;
    emit(state.copyWith(preset: preset));
    await load(deviceId: _deviceId);
  }
}
