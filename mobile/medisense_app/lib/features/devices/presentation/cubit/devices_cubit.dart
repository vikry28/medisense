import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/app_exception.dart';
import '../../../../core/models/device.dart';
import '../../../../core/service/realtime_service.dart';
import '../../../../core/storage/cache_store.dart';
import '../../domain/devices_repository.dart';

enum DevicesStatus { initial, loading, ready, error }

class DevicesState {
  const DevicesState({
    this.status = DevicesStatus.initial,
    this.devices = const <Device>[],
    this.selectedDeviceId,
    this.error,
    this.fromCache = false,
    this.mutating = false,
  });

  final DevicesStatus status;
  final List<Device> devices;
  final String? selectedDeviceId;
  final String? error;
  final bool fromCache;
  final bool mutating;

  bool get hasDevices => devices.isNotEmpty;

  Device? get selectedDevice {
    for (final device in devices) {
      if (device.id == selectedDeviceId) return device;
    }
    return null;
  }

  DevicesState copyWith({
    DevicesStatus? status,
    List<Device>? devices,
    String? selectedDeviceId,
    String? error,
    bool clearError = false,
    bool clearSelection = false,
    bool? fromCache,
    bool? mutating,
  }) {
    return DevicesState(
      status: status ?? this.status,
      devices: devices ?? this.devices,
      selectedDeviceId: clearSelection
          ? null
          : (selectedDeviceId ?? this.selectedDeviceId),
      error: clearError ? null : (error ?? this.error),
      fromCache: fromCache ?? this.fromCache,
      mutating: mutating ?? this.mutating,
    );
  }
}

class DevicesCubit extends Cubit<DevicesState> {
  DevicesCubit({
    required this._devices,
    required RealtimeService realtime,
    required this._cache,
  }) : super(const DevicesState()) {
    _statusSubscription = realtime.deviceStatuses.listen(_applyStatusEvent);
  }

  static const String _selectionKey = 'devices.selectedId';

  final DevicesRepository _devices;
  final CacheStore _cache;
  late final StreamSubscription<DeviceStatusEvent> _statusSubscription;

  int _loadToken = 0;

  Future<void> load() async {
    if (isClosed) return;
    final int token = ++_loadToken;
    _emit(state.copyWith(status: DevicesStatus.loading, clearError: true));

    try {
      final String? storedSelection = await _readStoredSelection();
      final cached = await _devices.cached();
      if (isClosed || token != _loadToken) return;
      if (cached != null && cached.isNotEmpty) {
        _emit(
          state.copyWith(
            status: DevicesStatus.ready,
            devices: cached,
            selectedDeviceId: _resolveSelection(
              cached,
              state.selectedDeviceId ?? storedSelection,
            ),
            fromCache: true,
          ),
        );
      }

      final devices = await _devices.list();
      if (isClosed || token != _loadToken) return;
      _emit(
        state.copyWith(
          status: DevicesStatus.ready,
          devices: devices,
          selectedDeviceId: _resolveSelection(
            devices,
            state.selectedDeviceId ?? storedSelection,
          ),
          fromCache: false,
          clearError: true,
        ),
      );
      await _persistSelection(state.selectedDeviceId);
    } on Object catch (error) {
      if (isClosed || token != _loadToken) return;
      final bool hasData = state.devices.isNotEmpty;
      _emit(
        state.copyWith(
          status: hasData ? DevicesStatus.ready : DevicesStatus.error,
          error: _message(error, fallback: 'Could not load your devices.'),
          fromCache: hasData,
        ),
      );
    }
  }

  Future<void> refresh() => load();

  /// Returns the paired device on success, or `null` when the request failed.
  Future<Device?> pair({
    required String deviceCode,
    String? pairingCode,
    String? name,
  }) async {
    if (isClosed || state.mutating) return null;
    _emit(state.copyWith(mutating: true, clearError: true));
    try {
      final device = await _devices.pair(
        deviceCode: deviceCode,
        pairingCode: pairingCode,
        name: name,
      );
      if (isClosed) return device;
      final devices = <Device>[
        ...state.devices.where((item) => item.id != device.id),
        device,
      ];
      _emit(
        state.copyWith(
          status: DevicesStatus.ready,
          devices: devices,
          selectedDeviceId: device.id,
          mutating: false,
          fromCache: false,
        ),
      );
      await _persistSelection(device.id);
      return device;
    } on Object catch (error) {
      if (isClosed) return null;
      _emit(state.copyWith(mutating: false, error: _message(error)));
      return null;
    }
  }

  Future<bool> rename(String deviceId, String name) async {
    if (isClosed || state.mutating) return false;
    _emit(state.copyWith(mutating: true, clearError: true));
    try {
      final updated = await _devices.rename(deviceId: deviceId, name: name);
      if (isClosed) return true;
      final devices = state.devices
          .map((device) {
            if (device.id != deviceId) return device;
            return device.merge(updated);
          })
          .toList(growable: false);
      _emit(
        state.copyWith(devices: devices, mutating: false, fromCache: false),
      );
      return true;
    } on Object catch (error) {
      if (isClosed) return false;
      _emit(state.copyWith(mutating: false, error: _message(error)));
      return false;
    }
  }

  Future<bool> unpair(String deviceId) async {
    if (isClosed || state.mutating) return false;
    _emit(state.copyWith(mutating: true, clearError: true));
    try {
      await _devices.unpair(deviceId);
      if (isClosed) return true;
      final devices = state.devices
          .where((device) => device.id != deviceId)
          .toList(growable: false);
      final selection = state.selectedDeviceId == deviceId
          ? _resolveSelection(devices, null)
          : state.selectedDeviceId;
      _emit(
        state.copyWith(
          devices: devices,
          selectedDeviceId: selection,
          clearSelection: selection == null,
          mutating: false,
          fromCache: false,
        ),
      );
      await _persistSelection(selection);
      return true;
    } on Object catch (error) {
      if (isClosed) return false;
      _emit(state.copyWith(mutating: false, error: _message(error)));
      return false;
    }
  }

  Future<PairingCode?> generatePairingCode(String deviceId) async {
    if (isClosed) return null;
    try {
      final PairingCode code = await _devices.generatePairingCode(deviceId);
      return isClosed ? null : code;
    } on Object catch (error) {
      if (isClosed) return null;
      _emit(state.copyWith(error: _message(error)));
      return null;
    }
  }

  Future<void> select(String deviceId) async {
    if (isClosed || state.selectedDeviceId == deviceId) return;
    _emit(state.copyWith(selectedDeviceId: deviceId));
    await _persistSelection(deviceId);
  }

  void clearError() {
    if (isClosed || state.error == null) return;
    _emit(state.copyWith(clearError: true));
  }

  /// Drops the cached session scope when the signed-in user changes.
  void reset() {
    if (isClosed) return;
    _loadToken++;
    _emit(const DevicesState());
  }

  void _applyStatusEvent(DeviceStatusEvent event) {
    if (isClosed) return;
    final index = state.devices.indexWhere(
      (device) => device.id == event.deviceId,
    );
    if (index < 0) return;

    final devices = List<Device>.of(state.devices);
    devices[index] = devices[index].copyWith(
      status: event.status,
      lastSeenAt: event.lastSeenAt,
    );
    _emit(state.copyWith(devices: devices));
  }

  String? _resolveSelection(List<Device> devices, String? preferred) {
    if (devices.isEmpty) return null;
    if (preferred != null && devices.any((device) => device.id == preferred)) {
      return preferred;
    }
    for (final device in devices) {
      if (device.isOnline) return device.id;
    }
    return devices.first.id;
  }

  Future<String?> _readStoredSelection() async {
    try {
      final cached = await _cache.read(_selectionKey);
      final value = cached?.asMap['deviceId'];
      return value is String && value.isNotEmpty ? value : null;
    } on Object {
      return null;
    }
  }

  Future<void> _persistSelection(String? deviceId) async {
    try {
      await _cache.write(_selectionKey, <String, dynamic>{
        'deviceId': deviceId,
      });
    } on Object {
      // A failed preference write must not break device management.
    }
  }

  void _emit(DevicesState next) {
    if (!isClosed) emit(next);
  }

  String _message(Object error, {String fallback = 'Something went wrong.'}) {
    if (error is AppException) return error.userMessage;
    return fallback;
  }

  @override
  Future<void> close() async {
    await _statusSubscription.cancel();
    return super.close();
  }
}
