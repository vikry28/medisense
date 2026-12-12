import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/ecg/ecg_buffer.dart';
import '../../../../core/logging/app_exception.dart';
import '../../../../core/models/alert.dart' show PageResult;
import '../../../../core/models/ecg.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/realtime/realtime_service.dart';
import '../../../../core/storage/cache_store.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../ecg/domain/ecg_repository.dart';
import '../../../measurements/domain/measurements_repository.dart';

enum DashboardStatus { idle, loading, ready, error }

class DashboardState {
  const DashboardState({
    this.status = DashboardStatus.idle,
    this.deviceId,
    this.measurement,
    this.recentMeasurements = const <Measurement>[],
    this.series = const <SeriesPoint>[],
    this.rangeHours = 1,
    this.ecgSamples = const <int>[],
    this.sampleRate,
    this.leadOff = false,
    this.ecgGap = false,
    this.ecgAvailable = false,
    this.connection = RealtimeConnection.disconnected,
    this.fromCache = false,
    this.error,
    this.updatedAt,
  });

  final DashboardStatus status;
  final String? deviceId;
  final Measurement? measurement;
  final List<Measurement> recentMeasurements;
  final List<SeriesPoint> series;
  final int rangeHours;
  final List<int> ecgSamples;
  final int? sampleRate;
  final bool leadOff;
  final bool ecgGap;
  final bool ecgAvailable;
  final RealtimeConnection connection;
  final bool fromCache;
  final String? error;
  final DateTime? updatedAt;

  bool get isLoading => status == DashboardStatus.loading;

  bool get isLive => connection == RealtimeConnection.connected;

  DashboardState copyWith({
    DashboardStatus? status,
    String? deviceId,
    Measurement? measurement,
    bool clearMeasurement = false,
    List<Measurement>? recentMeasurements,
    List<SeriesPoint>? series,
    int? rangeHours,
    List<int>? ecgSamples,
    int? sampleRate,
    bool? leadOff,
    bool? ecgGap,
    bool? ecgAvailable,
    RealtimeConnection? connection,
    bool? fromCache,
    String? error,
    bool clearError = false,
    DateTime? updatedAt,
  }) {
    return DashboardState(
      status: status ?? this.status,
      deviceId: deviceId ?? this.deviceId,
      measurement: clearMeasurement ? null : (measurement ?? this.measurement),
      recentMeasurements: recentMeasurements ?? this.recentMeasurements,
      series: series ?? this.series,
      rangeHours: rangeHours ?? this.rangeHours,
      ecgSamples: ecgSamples ?? this.ecgSamples,
      sampleRate: sampleRate ?? this.sampleRate,
      leadOff: leadOff ?? this.leadOff,
      ecgGap: ecgGap ?? this.ecgGap,
      ecgAvailable: ecgAvailable ?? this.ecgAvailable,
      connection: connection ?? this.connection,
      fromCache: fromCache ?? this.fromCache,
      error: clearError ? null : (error ?? this.error),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required this._measurements,
    required this._ecg,
    required RealtimeService realtime,
    required this._cache,
  }) : _realtime = realtime,
       super(DashboardState(connection: realtime.state)) {
    _measurementSubscription = realtime.measurements.listen(_onMeasurement);
    _ecgSubscription = realtime.ecgBatches.listen(_onEcgBatch);
    _connectionSubscription = realtime.connection.listen(_onConnection);
    _errorSubscription = realtime.errors.listen(_onRealtimeError);
  }

  final MeasurementsRepository _measurements;
  final EcgRepository _ecg;
  final RealtimeService _realtime;
  final CacheStore _cache;
  final EcgBuffer _buffer = EcgBuffer();

  late final StreamSubscription<Measurement> _measurementSubscription;
  late final StreamSubscription<EcgBatch> _ecgSubscription;
  late final StreamSubscription<RealtimeConnection> _connectionSubscription;
  late final StreamSubscription<String> _errorSubscription;

  String? _deviceId;
  DateTime? _lastCacheWrite;

  Future<void> start(String? deviceId) async {
    if (_deviceId == deviceId && state.status != DashboardStatus.idle) return;
    _deviceId = deviceId;
    _buffer.reset();
    _emit(
      DashboardState(
        status: DashboardStatus.loading,
        deviceId: deviceId,
        connection: _realtime.state,
      ),
    );

    if (deviceId == null) {
      _emit(state.copyWith(status: DashboardStatus.ready));
      return;
    }

    await _loadCachedSnapshot(deviceId);
    if (_deviceId != deviceId || isClosed) return;
    await _refreshFromRest(deviceId);
    await _realtime.subscribe(deviceId);
  }

  Future<void> refresh() async {
    final deviceId = _deviceId;
    if (deviceId == null) return;
    _emit(state.copyWith(status: DashboardStatus.loading, clearError: true));
    await _refreshFromRest(deviceId);
    await _realtime.subscribe(deviceId);
  }

  Future<void> setRange(int hours) async {
    if (hours == state.rangeHours) return;
    _emit(state.copyWith(rangeHours: hours));
    final deviceId = _deviceId;
    if (deviceId == null) return;
    try {
      final now = DateTime.now().toUtc();
      final series = await _measurements.series(
        from: now.subtract(Duration(hours: hours)),
        to: now,
        bucket: _bucketFor(hours),
        deviceId: deviceId,
      );
      if (_deviceId != deviceId || isClosed) return;
      _emit(state.copyWith(series: series));
    } on AppException catch (error) {
      if (_deviceId != deviceId || isClosed) return;
      _emit(state.copyWith(error: error.userMessage));
    }
  }

  String _bucketFor(int hours) {
    if (hours <= 1) return '5m';
    if (hours <= 6) return '15m';
    return '1h';
  }

  void acknowledgeGap() {
    _buffer.acknowledgeGap();
    _emit(state.copyWith(ecgGap: false));
  }

  Future<void> _loadCachedSnapshot(String deviceId) async {
    final cached = await _cache.read('dashboard.$deviceId');
    if (cached == null) return;

    final map = cached.asMap;
    final measurementJson = map['measurement'];
    final ecgJson = asJsonMap(map['ecg']);
    final samples = asIntList(ecgJson['samples']);
    final rate = asInt(ecgJson['sampleRate']);

    if (samples.isNotEmpty) {
      _buffer.load(samples, rate: rate, leadOff: asBool(ecgJson['leadOff']));
    }

    _emit(
      state.copyWith(
        status: DashboardStatus.ready,
        measurement: measurementJson is Map
            ? Measurement.fromJson(asJsonMap(measurementJson))
            : null,
        ecgSamples: _buffer.samples,
        sampleRate: _buffer.sampleRate,
        leadOff: _buffer.leadOff,
        ecgAvailable: _buffer.length > 0,
        fromCache: true,
        updatedAt: cached.savedAt,
      ),
    );
  }

  Future<void> _refreshFromRest(String deviceId) async {
    try {
      final now = DateTime.now().toUtc();
      final results = await Future.wait<Object?>(<Future<Object?>>[
        _measurements.latest(deviceId: deviceId),
        _ecg.latest(deviceId: deviceId),
        _measurements.series(
          from: now.subtract(Duration(hours: state.rangeHours)),
          to: now,
          bucket: _bucketFor(state.rangeHours),
          deviceId: deviceId,
        ),
        _measurements.history(deviceId: deviceId, limit: 3),
      ]);
      if (_deviceId != deviceId || isClosed) return;

      final measurement = results[0] as Measurement?;
      final batch = results[1] as EcgBatch?;
      final series = results[2] as List<SeriesPoint>;
      final recentPage = results[3] as PageResult<Measurement>;

      if (batch != null) {
        _buffer.load(
          batch.samples,
          rate: batch.sampleRate,
          leadOff: batch.leadOff,
        );
      }

      _emit(
        state.copyWith(
          status: DashboardStatus.ready,
          measurement: measurement,
          clearMeasurement: measurement == null,
          recentMeasurements: recentPage.items,
          series: series,
          ecgSamples: _buffer.samples,
          sampleRate: _buffer.sampleRate,
          leadOff: _buffer.leadOff,
          ecgAvailable: _buffer.length > 0,
          ecgGap: _buffer.hasGap,
          fromCache: false,
          clearError: true,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      await _writeSnapshot(force: true);
    } on AppException catch (error) {
      if (_deviceId != deviceId || isClosed) return;
      _emit(
        state.copyWith(
          status: state.status == DashboardStatus.ready
              ? DashboardStatus.ready
              : DashboardStatus.error,
          error: error.userMessage,
          fromCache: state.fromCache || _buffer.length > 0,
        ),
      );
    }
  }

  void _onMeasurement(Measurement measurement) {
    final deviceId = _deviceId;
    if (deviceId == null) return;
    if (measurement.deviceId.isNotEmpty && measurement.deviceId != deviceId) {
      return;
    }
    final List<Measurement> updatedRecent = <Measurement>[
      measurement,
      for (final Measurement existing in state.recentMeasurements)
        if (existing.id != measurement.id) existing,
    ].take(3).toList(growable: false);

    _emit(
      state.copyWith(
        status: DashboardStatus.ready,
        measurement: measurement,
        recentMeasurements: updatedRecent,
        clearError: true,
        fromCache: false,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    unawaited(_writeSnapshot());
  }

  void _onEcgBatch(EcgBatch batch) {
    final deviceId = _deviceId;
    if (deviceId == null) return;
    if (batch.deviceId.isNotEmpty && batch.deviceId != deviceId) return;
    if (!_buffer.append(batch)) return;

    _emit(
      state.copyWith(
        status: DashboardStatus.ready,
        ecgSamples: _buffer.samples,
        sampleRate: _buffer.sampleRate,
        leadOff: _buffer.leadOff,
        ecgGap: _buffer.hasGap,
        ecgAvailable: true,
        clearError: true,
        fromCache: false,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    unawaited(_writeSnapshot());
  }

  void _onConnection(RealtimeConnection connection) {
    _emit(state.copyWith(connection: connection));
    final deviceId = _deviceId;
    if (connection == RealtimeConnection.connected && deviceId != null) {
      unawaited(_resync(deviceId));
    }
  }

  void _onRealtimeError(String message) {
    if (message == 'DEVICE_NOT_FOUND') {
      _emit(
        state.copyWith(error: 'This device is not paired to your account.'),
      );
    }
  }

  Future<void> _resync(String deviceId) async {
    await _realtime.subscribe(deviceId);
    try {
      final to = DateTime.now().toUtc();
      final from = to.subtract(
        const Duration(seconds: AppConfig.ecgWindowSeconds),
      );
      final results = await Future.wait<Object?>(<Future<Object?>>[
        _ecg.window(
          deviceId: deviceId,
          from: from,
          to: to,
          limit: 8,
          maxPoints: AppConfig.ecgMaxSamples,
        ),
        _measurements.latest(deviceId: deviceId),
      ]);
      if (_deviceId != deviceId || isClosed) return;

      final window = results[0] as EcgWindow;
      final measurement = results[1] as Measurement?;
      if (window.samples.isNotEmpty) {
        _buffer.load(
          window.samples,
          rate: window.sampleRate,
          leadOff: window.leadOff,
        );
      }
      _emit(
        state.copyWith(
          measurement: measurement,
          clearMeasurement: measurement == null,
          ecgSamples: _buffer.samples,
          sampleRate: _buffer.sampleRate,
          leadOff: _buffer.leadOff,
          ecgAvailable: _buffer.length > 0,
          ecgGap: false,
          fromCache: false,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      await _writeSnapshot(force: true);
    } on Object {
      // A failed resync
    }
  }

  Future<void> _writeSnapshot({bool force = false}) async {
    final deviceId = _deviceId;
    if (deviceId == null) return;
    final now = DateTime.now();
    if (!force &&
        _lastCacheWrite != null &&
        now.difference(_lastCacheWrite!).inSeconds < 5) {
      return;
    }
    _lastCacheWrite = now;

    await _cache.write('dashboard.$deviceId', <String, dynamic>{
      'measurement': state.measurement?.toJson(),
      'ecg': <String, dynamic>{
        'samples': _buffer.samples,
        'sampleRate': _buffer.sampleRate,
        'leadOff': _buffer.leadOff,
      },
    });
  }

  void _emit(DashboardState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    final deviceId = _deviceId;
    if (deviceId != null) {
      unawaited(_realtime.unsubscribe(deviceId));
    }
    await Future.wait(<Future<void>>[
      _measurementSubscription.cancel(),
      _ecgSubscription.cancel(),
      _connectionSubscription.cancel(),
      _errorSubscription.cancel(),
    ]);
    return super.close();
  }
}
