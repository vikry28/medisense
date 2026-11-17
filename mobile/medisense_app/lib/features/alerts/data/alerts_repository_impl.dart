import '../../../core/models/alert.dart';
import '../../../core/network/api_client.dart';
import '../../../core/realtime/realtime_service.dart';
import '../../../core/utils/json_utils.dart';
import '../domain/alerts_repository.dart';

class AlertsRepositoryImpl implements AlertsRepository {
  AlertsRepositoryImpl({required this._api, required this._realtime});

  final ApiClient _api;
  final RealtimeService _realtime;

  @override
  Stream<AlertModel> get liveAlerts => _realtime.alerts;

  @override
  Future<PageResult<AlertModel>> list({
    AlertStatus? status,
    AlertParameter? parameter,
    String? cursor,
    int limit = 50,
  }) async {
    final result = await _api.get(
      '/alerts',
      query: <String, dynamic>{
        'status': status?.wire,
        'parameter': parameter?.wire,
        'cursor': cursor,
        'limit': limit,
      },
    );

    final items = (result.data is List)
        ? (result.data as List)
              .whereType<Map>()
              .map((item) => AlertModel.fromJson(asJsonMap(item)))
              .toList(growable: false)
        : const <AlertModel>[];

    return PageResult<AlertModel>(
      items: items,
      hasMore: result.meta?.hasMore ?? false,
      nextCursor: result.meta?.nextCursor,
    );
  }

  @override
  Future<AlertModel> markRead(String alertId) async {
    final result = await _api.patch('/alerts/$alertId/read');
    return AlertModel.fromJson(asJsonMap(result.data));
  }

  @override
  Future<int> markAllRead() async {
    final result = await _api.patch('/alerts/read-all');
    return asInt(asJsonMap(result.data)['updated']) ?? 0;
  }

  @override
  Future<List<AlertConfig>> configs() async {
    final result = await _api.get('/alerts/config');
    return _parseConfigs(result.data);
  }

  @override
  Future<List<AlertConfig>> updateConfigs(List<AlertConfig> configs) async {
    final result = await _api.put(
      '/alerts/config',
      body: <String, dynamic>{
        'configs': configs
            .map(
              (config) => <String, dynamic>{
                'parameter': config.parameter.wire,
                'minValue': config.minValue,
                'maxValue': config.maxValue,
                'enabled': config.enabled,
              },
            )
            .toList(growable: false),
      },
    );
    return _parseConfigs(result.data);
  }

  List<AlertConfig> _parseConfigs(Object? payload) {
    if (payload is! List) return const <AlertConfig>[];
    return payload
        .whereType<Map>()
        .map((item) => AlertConfig.fromJson(asJsonMap(item)))
        .toList(growable: false);
  }
}
