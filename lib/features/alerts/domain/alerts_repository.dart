import '../../../core/models/alert.dart';

abstract class AlertsRepository {
  Future<PageResult<AlertModel>> list({
    AlertStatus? status,
    AlertParameter? parameter,
    String? cursor,
    int limit = 50,
  });

  Future<AlertModel> markRead(String alertId);

  Future<int> markAllRead();

  Future<List<AlertConfig>> configs();

  Future<List<AlertConfig>> updateConfigs(List<AlertConfig> configs);

  Stream<AlertModel> get liveAlerts;
}
