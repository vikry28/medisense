abstract class PushTokenRegistrar {
  Future<void> register({required String token, required String platform});

  Future<void> unregister({required String token});
}
