import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/models/alert.dart' show PageResult;
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../measurements/domain/measurements_repository.dart';

enum HistoryRange {
  oneHour('1 h', Duration(hours: 1), '1m'),
  sixHours('6 h', Duration(hours: 6), '5m'),
  oneDay('24 h', Duration(days: 1), '15m'),
  sevenDays('7 d', Duration(days: 7), '1h');

  const HistoryRange(this.label, this.duration, this.bucket);

  final String label;
  final Duration duration;
  final String bucket;
}

enum HistoryStatus { initial, loading, ready, error }

class SeriesStats {
  const SeriesStats({this.min, this.max, this.average, this.sampleCount = 0});

  final double? min;
  final double? max;
  final double? average;
  final int sampleCount;

  bool get hasData => sampleCount > 0 && min != null && max != null;

  factory SeriesStats.fromSeries(
    List<SeriesPoint> points,
    MeasurementParameter parameter,
  ) {
    double? min;
    double? max;
    double weighted = 0;
    int weight = 0;

    for (final SeriesPoint point in points) {
      final double? value = parameter.seriesValueOf(point);
      if (value == null) continue;
      min = min == null ? value : math.min(min, value);
      max = max == null ? value : math.max(max, value);
      final int count = math.max(1, point.sampleCount);
      weighted += value * count;
      weight += count;
    }

    return SeriesStats(
      min: min,
      max: max,
      average: weight == 0 ? null : weighted / weight,
      sampleCount: weight,
    );
  }
}

class HistoryState {
  const HistoryState({
    this.status = HistoryStatus.initial,
    this.range = HistoryRange.oneDay,
    this.parameter = MeasurementParameter.heartRate,
    this.series = const <SeriesPoint>[],
    this.recent = const <Measurement>[],
    this.stats = const SeriesStats(),
    this.error,
  });

  final HistoryStatus status;
  final HistoryRange range;
  final MeasurementParameter parameter;
  final List<SeriesPoint> series;
  final List<Measurement> recent;
  final SeriesStats stats;
  final String? error;

  bool get isLoading => status == HistoryStatus.loading;

  bool get isEmpty => status == HistoryStatus.ready && series.isEmpty;

  HistoryState copyWith({
    HistoryStatus? status,
    HistoryRange? range,
    MeasurementParameter? parameter,
    List<SeriesPoint>? series,
    List<Measurement>? recent,
    SeriesStats? stats,
    String? error,
    bool clearError = false,
  }) {
    return HistoryState(
      status: status ?? this.status,
      range: range ?? this.range,
      parameter: parameter ?? this.parameter,
      series: series ?? this.series,
      recent: recent ?? this.recent,
      stats: stats ?? this.stats,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryState());

  static const int _recentLimit = 25;

  final MeasurementsRepository _repository;
  String? _deviceId;

  Future<void> load({String? deviceId}) async {
    _deviceId = deviceId;
    final HistoryRange range = state.range;
    final MeasurementParameter parameter = state.parameter;
    emit(state.copyWith(status: HistoryStatus.loading, clearError: true));

    final DateTime to = DateTime.now().toUtc();
    final DateTime from = to.subtract(range.duration);

    try {
      final List<Object?> results = await Future.wait<Object?>(
        <Future<Object?>>[
          _repository.series(
            from: from,
            to: to,
            bucket: range.bucket,
            parameter: parameter,
            deviceId: deviceId,
          ),
          _repository.history(
            deviceId: deviceId,
            parameter: parameter,
            from: from,
            to: to,
            limit: _recentLimit,
          ),
        ],
      );
      if (isClosed || !_isCurrent(range, parameter, deviceId)) return;

      final List<SeriesPoint> series = results[0] as List<SeriesPoint>;
      final PageResult<Measurement> page =
          results[1] as PageResult<Measurement>;

      emit(
        state.copyWith(
          status: HistoryStatus.ready,
          series: series,
          recent: page.items,
          stats: SeriesStats.fromSeries(series, parameter),
          clearError: true,
        ),
      );
    } on Object catch (error) {
      if (isClosed || !_isCurrent(range, parameter, deviceId)) return;
      emit(
        state.copyWith(
          status: HistoryStatus.error,
          error: describeError(error, fallback: 'Could not load history.'),
        ),
      );
    }
  }

  Future<void> refresh() => load(deviceId: _deviceId);

  Future<void> setRange(HistoryRange range) async {
    if (range == state.range) return;
    emit(state.copyWith(range: range));
    await load(deviceId: _deviceId);
  }

  Future<void> setParameter(MeasurementParameter parameter) async {
    if (parameter == state.parameter) return;
    emit(state.copyWith(parameter: parameter));
    await load(deviceId: _deviceId);
  }

  bool _isCurrent(
    HistoryRange range,
    MeasurementParameter parameter,
    String? deviceId,
  ) {
    return range == state.range &&
        parameter == state.parameter &&
        deviceId == _deviceId;
  }
}
