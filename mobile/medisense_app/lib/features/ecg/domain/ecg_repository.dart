import '../../../core/models/ecg.dart';

abstract class EcgRepository {
  Future<EcgBatch?> latest({String? deviceId});

  Future<EcgWindow> window({
    String? deviceId,
    required DateTime from,
    required DateTime to,
    int limit = 30,
    int maxPoints = 2000,
  });
}
