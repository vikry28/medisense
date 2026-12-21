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

  /// Individual Firebase products can be disabled without turning off FCM.
  static const bool firebaseAppCheckEnabled = bool.fromEnvironment(
    'FIREBASE_APP_CHECK_ENABLED',
    defaultValue: true,
  );

  static const bool firebaseCrashlyticsEnabled = bool.fromEnvironment(
    'FIREBASE_CRASHLYTICS_ENABLED',
    defaultValue: true,
  );

  static const bool firebaseAnalyticsEnabled = bool.fromEnvironment(
    'FIREBASE_ANALYTICS_ENABLED',
    defaultValue: true,
  );

  static const bool firebasePerformanceEnabled = bool.fromEnvironment(
    'FIREBASE_PERFORMANCE_ENABLED',
    defaultValue: true,
  );

  /// Optional App Check debug token, registered in the Firebase console under
  /// App Check → Apps → Manage debug tokens. Leave empty to use the token
  /// printed in the debug log.
  static const String firebaseAppCheckDebugToken = String.fromEnvironment(
    'FIREBASE_APP_CHECK_DEBUG_TOKEN',
    defaultValue: '',
  );

  /// Web/server OAuth client ID. Android Credential Manager uses it to mint an
  /// ID token whose audience the backend can verify.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  /// iOS OAuth client ID. It may also come from GIDClientID in Info.plist.
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue: '',
  );

  static bool get isGoogleConfigured => googleServerClientId.isNotEmpty;

  static const bool passkeysEnabled = bool.fromEnvironment(
    'PASSKEYS_ENABLED',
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
