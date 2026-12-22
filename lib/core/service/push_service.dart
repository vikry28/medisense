import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../config/app_config.dart';
import '../logging/firebase_bootstrap.dart';
import '../logging/app_logger.dart';
import '../permissions/notification_permission.dart';
import 'push_token_registrar.dart';

const String _channelId = 'medisense_alerts';
const String _channelName = 'MediSense alerts';
const String _channelDescription =
    'Vital sign threshold and device connection alerts.';
const String _fallbackRoute = '/alerts';

@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {
  // Notification payloads are rendered by the system tray. Data-only messages
}

class PushService {
  PushService({
    this.permissions = const NotificationPermissionService(),
    this.tokenRegistrar,
  });

  final NotificationPermissionService permissions;
  final PushTokenRegistrar? tokenRegistrar;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  GoRouter? _router;
  bool _initialized = false;
  String? _currentToken;

  Future<void> initialize(GoRouter router) async {
    if (_initialized) return;
    _initialized = true;
    _router = router;

    await _initializeLocalNotifications();
    if (!AppConfig.firebaseEnabled) {
      AppLogger.info('Push messaging disabled by FIREBASE_ENABLED.');
      return;
    }

    try {
      await FirebaseBootstrap.initialize();
      if (!FirebaseBootstrap.isInitialized) {
        AppLogger.warning('Push messaging unavailable; Firebase is not ready.');
        return;
      }
      FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);

      final FirebaseMessaging messaging = FirebaseMessaging.instance;
      final NotificationPermissionState permission = await permissions
          .request();
      if (permission == NotificationPermissionState.permanentlyDenied ||
          permission == NotificationPermissionState.restricted) {
        AppLogger.warning(
          'Notifications are blocked in system settings; enable them to '
          'receive alerts.',
        );
      } else {
        await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      await messaging.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: false,
        sound: false,
      );

      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);
      messaging.onRegistered.listen(_handleToken);
      await messaging.register();

      final RemoteMessage? initial = await messaging.getInitialMessage();
      if (initial != null) _onMessageOpened(initial);
    } on Object catch (error) {
      AppLogger.warning('Push messaging unavailable', error: error);
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings android = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const DarwinInitializationSettings darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: android,
          iOS: darwin,
          macOS: darwin,
        ),
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );

      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
      );
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    } on Object catch (error) {
      AppLogger.warning('Local notifications unavailable', error: error);
    }
  }

  void _handleToken(String? token) {
    if (token == null || token.isEmpty) return;
    _currentToken = token;
    AppLogger.debug(
      'FCM registration received',
      context: <String, Object?>{'token': AppLogger.fingerprint(token)},
    );
    _registerToken(token);
  }

  String get _platform {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'ios';
      default:
        return 'android';
    }
  }

  Future<void> _registerToken(String token) async {
    final PushTokenRegistrar? registrar = tokenRegistrar;
    if (registrar == null) return;
    try {
      await registrar.register(token: token, platform: _platform);
      AppLogger.debug('FCM token registered with backend');
    } on Object catch (error) {
      AppLogger.debug('FCM token registration deferred: $error');
    }
  }

  Future<void> onSignedIn() async {
    final String? token = _currentToken;
    if (token != null) {
      await _registerToken(token);
    }
  }

  Future<void> onSignedOut() async {
    final String? token = _currentToken;
    final PushTokenRegistrar? registrar = tokenRegistrar;
    if (token == null || registrar == null) return;
    try {
      await registrar.unregister(token: token);
      AppLogger.debug('FCM token unregistered from backend');
    } on Object catch (error) {
      AppLogger.debug('FCM token unregistration skipped: $error');
    }
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final RemoteNotification? notification = message.notification;
    final String title = notification?.title ?? 'MediSense alert';
    final String body = notification?.body ?? 'A vital sign needs attention.';

    try {
      await _local.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: _routeFor(message),
      );
    } on Object catch (error) {
      AppLogger.warning('Failed to show notification', error: error);
    }
  }

  void _onMessageOpened(RemoteMessage message) {
    _openRoute(_routeFor(message));
  }

  void _onNotificationResponse(NotificationResponse response) {
    _openRoute(response.payload);
  }

  void _openRoute(String? route) {
    if (route == null || route.isEmpty) return;
    final String target = route.startsWith('/') ? route : _fallbackRoute;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _router?.go(target);
      } on Object catch (error) {
        AppLogger.warning('Failed to open push route $target', error: error);
      }
    });
  }

  String _routeFor(RemoteMessage message) {
    final Object? route = message.data['route'];
    if (route is String && route.startsWith('/')) return route;
    return _fallbackRoute;
  }
}
