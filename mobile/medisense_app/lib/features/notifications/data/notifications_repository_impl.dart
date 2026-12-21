import '../../../core/network/api_client.dart';
import '../../../core/service/push_token_registrar.dart';

class NotificationsRepositoryImpl implements PushTokenRegistrar {
  NotificationsRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<void> register({
    required String token,
    required String platform,
  }) async {
    await _api.post(
      '/notifications/device-tokens',
      body: <String, dynamic>{'token': token, 'platform': platform},
    );
  }

  @override
  Future<void> unregister({required String token}) async {
    await _api.delete(
      '/notifications/device-tokens',
      body: <String, dynamic>{'token': token},
    );
  }
}
