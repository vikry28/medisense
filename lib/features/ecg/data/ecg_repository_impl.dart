import '../../../core/models/ecg.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_utils.dart';
import '../domain/ecg_repository.dart';

class EcgRepositoryImpl implements EcgRepository {
  EcgRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<EcgBatch?> latest({String? deviceId}) async {
    final result = await _api.get(
      '/ecg/latest',
      query: <String, dynamic>{'deviceId': deviceId},
    );
    if (result.data == null) return null;
    return EcgBatch.fromJson(asJsonMap(result.data));
  }

  @override
  Future<EcgWindow> window({
    String? deviceId,
    required DateTime from,
    required DateTime to,
    int limit = 30,
    int maxPoints = 2000,
  }) async {
    final result = await _api.get(
      '/ecg',
      query: <String, dynamic>{
        'deviceId': deviceId,
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
        'limit': limit,
        'maxPoints': maxPoints,
      },
    );
    return EcgWindow.fromJson(asJsonMap(result.data));
  }
}
