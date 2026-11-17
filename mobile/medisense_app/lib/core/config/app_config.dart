class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/realtime',
  );

  static const String environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const bool firebaseEnabled = bool.fromEnvironment(
    'FIREBASE_ENABLED',
    defaultValue: true,
  );

  static String get apiRoot => '$apiBaseUrl/api/v1';

  static bool get isProduction => environmentName == 'production';

  static const int ecgWindowSeconds = 6;

  static const int ecgMaxSamples = 1500;

  static const int accessTokenRefreshLeewaySeconds = 60;

  static const Duration cacheTtl = Duration(minutes: 15);

  static const int pageSize = 50;
}
