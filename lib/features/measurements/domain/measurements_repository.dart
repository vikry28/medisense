import '../../../core/models/alert.dart' show PageResult;
import '../../../core/models/measurement.dart';

abstract class MeasurementsRepository {
  Future<Measurement?> latest({String? deviceId});

  Future<PageResult<Measurement>> history({
    String? deviceId,
    MeasurementParameter? parameter,
    DateTime? from,
    DateTime? to,
    String? cursor,
    int limit = 50,
  });

  Future<List<SeriesPoint>> series({
    required DateTime from,
    required DateTime to,
    required String bucket,
    MeasurementParameter? parameter,
    String? deviceId,
  });
}
