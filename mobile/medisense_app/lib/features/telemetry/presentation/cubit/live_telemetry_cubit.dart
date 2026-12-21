import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ecg/ecg_buffer.dart';
import '../../../../core/models/ecg.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/service/realtime_service.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../ecg/domain/ecg_repository.dart';
import '../../../measurements/domain/measurements_repository.dart';

enum LiveTelemetryStatus { initial, loading, ready, error }

class LiveTelemetryState {
  LiveTelemetryState({
    this.status = LiveTelemetryStatus.initial,
    this.deviceId,
    this.measurement,
    this.samples = const <int>[],
    this.sampleRate,
    this.connection = RealtimeConnection.disconnected,
    this.visualPaused = false,
    this.packetCount = 0,
    this.lastEventAt,
    this.error,
    DateTime? sessionStartedAt,
    DateTime? now,
  }) : sessionStartedAt = sessionStartedAt ?? DateTime.now(),
       now = now ?? DateTime.now();

  final LiveTelemetryStatus status;
  final String? deviceId;
  final Measurement? measurement;
  final List<int> samples;
  final int? sampleRate;
  final RealtimeConnection connection;
  final bool visualPaused;
  final int packetCount;
  final DateTime? lastEventAt;
  final String? error;
  final DateTime sessionStartedAt;
  final DateTime now;

  bool get isLive => connection == RealtimeConnection.connected;

  bool get isLoading => status == LiveTelemetryStatus.loading;

  Duration get sessionDuration {
    final Duration elapsed = now.difference(sessionStartedAt);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  LiveTelemetryState copyWith({
    LiveTelemetryStatus? status,
    String? deviceId,
    bool clearDeviceId = false,
    Measurement? measurement,
    bool clearMeasurement = false,
    List<int>? samples,
    bool clearSamples = false,
    int? sampleRate,
    bool clearSampleRate = false,
    RealtimeConnection? connection,
    bool? visualPaused,
    int? packetCount,
    DateTime? lastEventAt,
    bool clearLastEvent = false,
    String? error,
    bool clearError = false,
    DateTime? sessionStartedAt,
    DateTime? now,
  }) {
    return LiveTelemetryState(
      status: status ?? this.status,
      deviceId: clearDeviceId ? null : (deviceId ?? this.deviceId),
      measurement: clearMeasurement ? null : (measurement ?? this.measurement),
      samples: clearSamples ? const <int>[] : (samples ?? this.samples),
      sampleRate: clearSampleRate ? null : (sampleRate ?? this.sampleRate),
      connection: connection ?? this.connection,
      visualPaused: visualPaused ?? this.visualPaused,
      packetCount: packetCount ?? this.packetCount,
      lastEventAt: clearLastEvent ? null : (lastEventAt ?? this.lastEventAt),
      error: clearError ? null : (error ?? this.error),
      sessionStartedAt: sessionStartedAt ?? this.sessionStartedAt,
      now: now ?? this.now,
    );
  }

  factory LiveTelemetryState.seeded() {
    final DateTime now = DateTime.now();
    return LiveTelemetryState(sessionStartedAt: now, now: now);
  }
}

class LiveTelemetryCubit extends Cubit<LiveTelemetryState> {
  LiveTelemetryCubit({
    required this._measurements,
    required this._ecg,
    required RealtimeService realtime,
  }) : _realtime = realtime,
       super(LiveTelemetryState.seeded()) {
    _measurementSubscription = realtime.measurements.listen(_onMeasurement);
    _ecgSubscription = realtime.ecgBatches.listen(_onEcgBatch);
    _connectionSubscription = realtime.connection.listen(_onConnection);
    _errorSubscription = realtime.errors.listen(_onRealtimeError);
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _emit(state.copyWith(now: DateTime.now()));
    });
  }

  final MeasurementsRepository _measurements;
  final EcgRepository _ecg;
  final RealtimeService _realtime;
  final EcgBuffer _buffer = EcgBuffer();

  late final StreamSubscription<Measurement> _measurementSubscription;
  late final StreamSubscription<EcgBatch> _ecgSubscription;
  late final StreamSubscription<RealtimeConnection> _connectionSubscription;
  late final StreamSubscription<String> _errorSubscription;
  late final Timer _tickTimer;

  String? _deviceId;
  int _loadGeneration = 0;

  Future<void> start(String? deviceId) async {
    if (isClosed) return;
    if (_deviceId == deviceId && state.status != LiveTelemetryStatus.initial) {
      return;
    }

    final String? previous = _deviceId;
    if (previous != null && previous != deviceId) {
      unawaited(_realtime.unsubscribe(previous));
    }
    _deviceId = deviceId;
    final int generation = ++_loadGeneration;
    _buffer.reset();
    final DateTime now = DateTime.now();
    _emit(
      state.copyWith(
        status: LiveTelemetryStatus.loading,
        deviceId: deviceId,
        clearDeviceId: deviceId == null,
        clearMeasurement: true,
        samples: const <int>[],
        clearSampleRate: true,
        visualPaused: false,
        packetCount: 0,
        clearLastEvent: true,
        clearSamples: true,
        connection: _realtime.state,
        clearError: true,
        sessionStartedAt: now,
        now: now,
      ),
    );

    if (deviceId == null) {
      _emit(state.copyWith(status: LiveTelemetryStatus.ready));
      return;
    }

    await _load(deviceId, generation);
    if (_deviceId != deviceId ||
        generation != _loadGeneration ||
        isClosed) {
      return;
    }
    await _subscribeRealtime(deviceId);
  }

  Future<void> refresh() async {
    if (isClosed || state.status == LiveTelemetryStatus.loading) return;
    final String? deviceId = _deviceId;
    if (deviceId == null) return;
    final int generation = ++_loadGeneration;
    _emit(
      state.copyWith(status: LiveTelemetryStatus.loading, clearError: true),
    );
    await _load(deviceId, generation);
    if (_deviceId != deviceId ||
        generation != _loadGeneration ||
        isClosed) {
      return;
    }
    await _subscribeRealtime(deviceId);
  }

  Future<void> _subscribeRealtime(String deviceId) async {
    if (_deviceId != deviceId || isClosed) return;
    try {
      await _realtime.subscribe(deviceId);
    } on Object catch (error) {
      if (_deviceId != deviceId || isClosed) return;
      _emit(
        state.copyWith(
          status: state.status == LiveTelemetryStatus.ready
              ? LiveTelemetryStatus.ready
              : LiveTelemetryStatus.error,
          error: describeError(
            error,
            fallback: 'Could not connect to live telemetry.',
          ),
        ),
      );
    }
  }

  void toggleVisualPause() {
    if (isClosed) return;
    final bool next = !state.visualPaused;
    _emit(
      state.copyWith(
        visualPaused: next,
        samples: next ? state.samples : _buffer.samples,
      ),
    );
  }

  void markEvent() {
    if (isClosed) return;
    _emit(state.copyWith(lastEventAt: DateTime.now()));
  }

  Future<void> _load(String deviceId, int generation) async {
    try {
      final List<Object?> results = await Future.wait<Object?>(
        <Future<Object?>>[
          _measurements.latest(deviceId: deviceId),
          _ecg.latest(deviceId: deviceId),
        ],
      );
      if (!_isCurrent(deviceId, generation)) return;

      final Measurement? measurement = results[0] as Measurement?;
      final EcgBatch? batch = results[1] as EcgBatch?;
      if (batch != null && batch.samples.isNotEmpty) {
        _buffer.load(batch.samples, rate: batch.sampleRate);
      }

      _emit(
        state.copyWith(
          status: LiveTelemetryStatus.ready,
          measurement: measurement,
          clearMeasurement: measurement == null,
          samples: _buffer.samples,
          sampleRate: _buffer.sampleRate,
          clearError: true,
        ),
      );
    } on Object catch (error) {
      if (!_isCurrent(deviceId, generation)) return;
      _emit(
        state.copyWith(
          status: state.status == LiveTelemetryStatus.ready
              ? LiveTelemetryStatus.ready
              : LiveTelemetryStatus.error,
          error: describeError(
            error,
            fallback: 'Could not start live telemetry.',
          ),
        ),
      );
    }
  }

  void _onMeasurement(Measurement measurement) {
    final String? deviceId = _deviceId;
    if (deviceId == null || isClosed) return;
    if (measurement.deviceId.isNotEmpty && measurement.deviceId != deviceId) {
      return;
    }
    _emit(
      state.copyWith(
        status: LiveTelemetryStatus.ready,
        measurement: measurement,
        clearError: true,
      ),
    );
  }

  void _onEcgBatch(EcgBatch batch) {
    final String? deviceId = _deviceId;
    if (deviceId == null || isClosed) return;
    if (batch.deviceId.isNotEmpty && batch.deviceId != deviceId) return;
    if (!_buffer.append(batch)) return;

    _emit(
      state.copyWith(
        status: LiveTelemetryStatus.ready,
        packetCount: state.packetCount + batch.samples.length,
        sampleRate: _buffer.sampleRate,
        samples: state.visualPaused ? state.samples : _buffer.samples,
        clearError: true,
      ),
    );
  }

  void _onConnection(RealtimeConnection connection) {
    if (isClosed) return;
    _emit(state.copyWith(connection: connection));
  }

  void _onRealtimeError(String message) {
    if (isClosed) return;
    if (message == 'DEVICE_NOT_FOUND') {
      _emit(
        state.copyWith(error: 'This device is not paired to your account.'),
      );
    }
  }

  bool _isCurrent(String deviceId, int generation) =>
      !isClosed && _deviceId == deviceId && generation == _loadGeneration;

  void _emit(LiveTelemetryState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    final String? deviceId = _deviceId;
    if (deviceId != null) {
      unawaited(_realtime.unsubscribe(deviceId));
    }
    _tickTimer.cancel();
    await Future.wait<void>(<Future<void>>[
      _measurementSubscription.cancel(),
      _ecgSubscription.cancel(),
      _connectionSubscription.cancel(),
      _errorSubscription.cancel(),
    ]);
    return super.close();
  }
}
