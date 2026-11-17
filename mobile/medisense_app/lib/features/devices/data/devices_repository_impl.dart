import '../../../core/models/device.dart';
import '../../../core/network/api_client.dart';
import '../../../core/realtime/realtime_service.dart';
import '../../../core/storage/cache_store.dart';
import '../../../core/utils/json_utils.dart';
import '../domain/devices_repository.dart';

class DevicesRepositoryImpl implements DevicesRepository {
  DevicesRepositoryImpl({
    required this._api,
    required this._realtime,
    required this._cache,
  });

  static const String _listKey = 'devices.list';

  final ApiClient _api;
  final RealtimeService _realtime;
  final CacheStore _cache;

  @override
  Stream<DeviceStatusEvent> get statusEvents => _realtime.deviceStatuses;

  @override
  Future<List<Device>> list() async {
    final result = await _api.get('/devices');
    final devices = _parseList(result.data);
    await _cacheDevices(devices);
    return devices;
  }

  @override
  Future<List<Device>?> cached() async {
    final cached = await _cache.read(_listKey);
    if (cached == null || cached.value is! List) return null;
    return _parseList(cached.value);
  }

  @override
  Future<Device> pair({
    required String deviceCode,
    String? pairingCode,
    String? name,
  }) async {
    final result = await _api.post(
      '/devices/pair',
      body: <String, dynamic>{
        'deviceCode': deviceCode.trim(),
        if (pairingCode != null && pairingCode.trim().isNotEmpty)
          'pairingCode': pairingCode.trim(),
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      },
    );
    return Device.fromJson(asJsonMap(result.data));
  }

  @override
  Future<Device> rename({
    required String deviceId,
    required String name,
  }) async {
    final result = await _api.patch(
      '/devices/$deviceId',
      body: <String, dynamic>{'name': name.trim()},
    );
    return Device.fromJson(asJsonMap(result.data));
  }

  @override
  Future<void> unpair(String deviceId) async {
    await _api.delete('/devices/$deviceId');
    final cached = await this.cached();
    if (cached != null) {
      await _cacheDevices(
        cached.where((device) => device.id != deviceId).toList(growable: false),
      );
    }
  }

  @override
  Future<PairingCode> generatePairingCode(String deviceId) async {
    final result = await _api.post('/devices/$deviceId/pairing-code');
    final data = asJsonMap(result.data);
    return PairingCode(
      code: asString(data['pairingCode']) ?? '',
      expiresAt: asDate(data['expiresAt']) ?? DateTime.now().toUtc(),
    );
  }

  List<Device> _parseList(Object? payload) {
    if (payload is! List) return const <Device>[];
    return payload
        .whereType<Map>()
        .map((item) => Device.fromJson(asJsonMap(item)))
        .toList(growable: false);
  }

  Future<void> _cacheDevices(List<Device> devices) {
    return _cache.write(
      _listKey,
      devices.map((device) => device.toJson()).toList(growable: false),
    );
  }
}
