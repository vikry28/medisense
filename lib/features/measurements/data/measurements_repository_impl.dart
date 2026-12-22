import '../../../core/models/alert.dart' show PageResult;
import '../../../core/models/measurement.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_utils.dart';
import '../domain/measurements_repository.dart';

class MeasurementsRepositoryImpl implements MeasurementsRepository {
  MeasurementsRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Measurement?> latest({String? deviceId}) async {
    final result = await _api.get(
      '/measurements/latest',
      query: <String, dynamic>{'deviceId': deviceId},
    );
    if (result.data == null) return null;
    return Measurement.fromJson(asJsonMap(result.data));
  }

  @override
  Future<PageResult<Measurement>> history({
    String? deviceId,
    MeasurementParameter? parameter,
    DateTime? from,
    DateTime? to,
    String? cursor,
    int limit = 50,
  }) async {
    final result = await _api.get(
      '/measurements',
      query: <String, dynamic>{
        'deviceId': deviceId,
        'parameter': parameter?.wire,
        'from': from?.toUtc().toIso8601String(),
        'to': to?.toUtc().toIso8601String(),
        'cursor': cursor,
        'limit': limit,
      },
    );

    final items = (result.data is List)
        ? (result.data as List)
              .whereType<Map>()
              .map((item) => Measurement.fromJson(asJsonMap(item)))
              .toList(growable: false)
        : const <Measurement>[];

    return PageResult<Measurement>(
      items: items,
      hasMore: result.meta?.hasMore ?? false,
      nextCursor: result.meta?.nextCursor,
      total: result.meta?.total,
    );
  }

  @override
  Future<List<SeriesPoint>> series({
    required DateTime from,
    required DateTime to,
    required String bucket,
    MeasurementParameter? parameter,
    String? deviceId,
  }) async {
    final result = await _api.get(
      '/measurements/series',
      query: <String, dynamic>{
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
        'bucket': bucket,
        'parameter': parameter?.wire,
        'deviceId': deviceId,
      },
    );

    if (result.data is! List) return const <SeriesPoint>[];
    return (result.data as List)
        .whereType<Map>()
        .map((item) => SeriesPoint.fromJson(asJsonMap(item)))
        .toList(growable: false);
  }
}
