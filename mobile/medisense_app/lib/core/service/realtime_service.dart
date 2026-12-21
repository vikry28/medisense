import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../config/app_config.dart';
import '../logging/app_exception.dart';
import '../logging/app_logger.dart';
import '../models/alert.dart';
import '../models/device.dart';
import '../models/ecg.dart';
import '../models/measurement.dart';
import '../network/session_manager.dart';
import '../utils/json_utils.dart';

enum RealtimeConnection { disconnected, connecting, connected }

class RealtimeService {
  RealtimeService({required this._session, this.onSessionExpired});

  static const int _maxReconnectDelaySeconds = 30;

  final SessionManager _session;
  final void Function()? onSessionExpired;

  final StreamController<Measurement> _measurements =
      StreamController<Measurement>.broadcast();
  final StreamController<EcgBatch> _ecgBatches =
      StreamController<EcgBatch>.broadcast();
  final StreamController<DeviceStatusEvent> _deviceStatuses =
      StreamController<DeviceStatusEvent>.broadcast();
  final StreamController<AlertModel> _alerts =
      StreamController<AlertModel>.broadcast();
  final StreamController<RealtimeConnection> _connection =
      StreamController<RealtimeConnection>.broadcast();
  final StreamController<String> _errors = StreamController<String>.broadcast();

  io.Socket? _socket;
  StreamSubscription<void>? _sessionSubscription;
  Timer? _reconnectTimer;
  RealtimeConnection _state = RealtimeConnection.disconnected;
  String? _deviceId;
  int _attempt = 0;
  bool _forceRefresh = false;
  bool _disposed = false;

  Stream<Measurement> get measurements => _measurements.stream;

  Stream<EcgBatch> get ecgBatches => _ecgBatches.stream;

  Stream<DeviceStatusEvent> get deviceStatuses => _deviceStatuses.stream;

  Stream<AlertModel> get alerts => _alerts.stream;

  Stream<RealtimeConnection> get connection => _connection.stream;

  Stream<String> get errors => _errors.stream;

  RealtimeConnection get state => _state;

  String? get subscribedDeviceId => _deviceId;

  void start() {
    _sessionSubscription ??= _session.onSessionExpired.listen((_) {
      disconnect();
    });
  }

  Future<void> connect() async {
    if (_disposed || _socket?.connected == true) return;
    _reconnectTimer?.cancel();
    _setConnection(RealtimeConnection.connecting);

    if (_sessionSubscription == null) start();

    try {
      final tokens = await _session.accessToken(forceRefresh: _forceRefresh);
      _forceRefresh = false;
      _socket?.dispose();
      final socket = io.io(AppConfig.wsBaseUrl, <String, dynamic>{
        'transports': <String>['websocket'],
        'autoConnect': false,
        'reconnection': false,
        'forceNew': true,
        'auth': <String, dynamic>{'token': tokens.accessToken},
      });
      _socket = socket;
      _bind(socket);
      socket.connect();
    } on AppException catch (error) {
      _setConnection(RealtimeConnection.disconnected);
      if (error.isSessionExpired) {
        onSessionExpired?.call();
      } else {
        _scheduleReconnect();
      }
    } on Object catch (error) {
      AppLogger.warning('Realtime connect failed', error: error);
      _setConnection(RealtimeConnection.disconnected);
      _scheduleReconnect();
    }
  }

  Future<void> subscribe(String deviceId) async {
    _deviceId = deviceId;
    final socket = _socket;
    if (socket == null || !socket.connected) return;
    socket.emitWithAck('device:subscribe', <String, dynamic>{
      'deviceId': deviceId,
    }, ack: (dynamic _) {});
  }

  Future<void> unsubscribe(String deviceId) async {
    if (_deviceId == deviceId) _deviceId = null;
    final socket = _socket;
    if (socket == null || !socket.connected) return;
    socket.emit('device:unsubscribe', <String, dynamic>{'deviceId': deviceId});
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _socket?.dispose();
    _socket = null;
    _deviceId = null;
    _setConnection(RealtimeConnection.disconnected);
  }

  void _bind(io.Socket socket) {
    socket.onConnect((_) {
      _attempt = 0;
      _setConnection(RealtimeConnection.connected);
      final deviceId = _deviceId;
      if (deviceId != null) subscribe(deviceId);
    });

    socket.on('disconnect', (_) {
      if (_disposed) return;
      _setConnection(RealtimeConnection.disconnected);
      _scheduleReconnect();
    });

    socket.onConnectError((dynamic error) {
      final message = error?.toString() ?? 'unknown';
      AppLogger.warning('Realtime connection error', error: message);
      final normalized = message.toLowerCase();
      if (normalized.contains('token') ||
          normalized.contains('auth') ||
          normalized.contains('unauthorized')) {
        _forceRefresh = true;
      }
      _setConnection(RealtimeConnection.disconnected);
      _scheduleReconnect();
    });

    socket.onError((dynamic error) {
      AppLogger.debug('Realtime socket error: $error');
    });

    socket.on('measurement:update', (dynamic data) {
      if (data is! Map) return;
      _emit(_measurements, () => Measurement.fromJson(asJsonMap(data)));
    });

    socket.on('ecg:update', (dynamic data) {
      if (data is! Map) return;
      _emit(_ecgBatches, () => EcgBatch.fromJson(asJsonMap(data)));
    });

    socket.on('device:status', (dynamic data) {
      if (data is! Map) return;
      _emit(_deviceStatuses, () => DeviceStatusEvent.fromJson(asJsonMap(data)));
    });

    socket.on('alert:new', (dynamic data) {
      if (data is! Map) return;
      _emit(_alerts, () => AlertModel.fromJson(asJsonMap(data)));
    });

    socket.on('exception', (dynamic data) {
      final map = asJsonMap(data);
      final message = asString(map['message']) ?? 'Realtime request failed.';
      if (!_errors.isClosed) _errors.add(message);
    });
  }

  void _emit<T>(StreamController<T> controller, T Function() build) {
    if (controller.isClosed) return;
    try {
      controller.add(build());
    } on Object catch (error) {
      AppLogger.warning('Failed to parse realtime event', error: error);
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    final delaySeconds = _backoffSeconds(_attempt);
    _attempt++;
    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      connect();
    });
  }

  static int _backoffSeconds(int attempt) {
    final base = 1 << attempt.clamp(0, 5);
    return base.clamp(1, _maxReconnectDelaySeconds);
  }

  void _setConnection(RealtimeConnection next) {
    if (_state == next) return;
    _state = next;
    if (!_connection.isClosed) _connection.add(next);
  }

  Future<void> dispose() async {
    _disposed = true;
    _reconnectTimer?.cancel();
    await _sessionSubscription?.cancel();
    _socket?.dispose();
    await Future.wait(<Future<void>>[
      _measurements.close(),
      _ecgBatches.close(),
      _deviceStatuses.close(),
      _alerts.close(),
      _connection.close(),
      _errors.close(),
    ]);
  }
}
