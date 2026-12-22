import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../firebase_options.dart';
import '../config/app_config.dart';
import 'app_logger.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static bool _handlersInstalled = false;
  static FirebaseAnalytics? _analytics;
  static FirebaseAnalyticsObserver? _analyticsObserver;

  static bool get isInitialized => _initialized;

  static FirebaseAnalytics? get analytics => _analytics;

  /// Navigator observer that reports screen views to Firebase Analytics.
  static NavigatorObserver? get analyticsObserver => _analyticsObserver;

  static Future<void> initialize() async {
    if (_initialized || !AppConfig.firebaseEnabled) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      await _activateAppCheck();
      await _configureCrashlytics();
      await _configureAnalytics();
      await _configurePerformance();
      _initialized = true;

      AppLogger.info(
        'Firebase initialized',
        context: <String, Object?>{
          'environment': AppConfig.environmentName,
          'appCheck': AppConfig.firebaseAppCheckEnabled,
          'crashlytics': AppConfig.firebaseCrashlyticsEnabled,
          'analytics': AppConfig.firebaseAnalyticsEnabled,
          'performance': AppConfig.firebasePerformanceEnabled,
        },
      );
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        'Firebase unavailable; continuing without Firebase telemetry',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<void> _activateAppCheck() async {
    if (!AppConfig.firebaseAppCheckEnabled) return;

    final String? debugToken = AppConfig.firebaseAppCheckDebugToken.isEmpty
        ? null
        : AppConfig.firebaseAppCheckDebugToken;

    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kDebugMode
            ? AndroidDebugProvider(debugToken: debugToken)
            : const AndroidPlayIntegrityProvider(),
        providerApple: kDebugMode
            ? AppleDebugProvider(debugToken: debugToken)
            : const AppleAppAttestWithDeviceCheckFallbackProvider(),
      );
      AppLogger.debug(
        'Firebase App Check activated',
        context: <String, Object?>{
          'provider': kDebugMode ? 'debug' : 'production',
        },
      );
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        'Firebase App Check unavailable',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<void> _configureCrashlytics() async {
    final FirebaseCrashlytics crashlytics = FirebaseCrashlytics.instance;

    try {
      await crashlytics.setCrashlyticsCollectionEnabled(
        AppConfig.firebaseCrashlyticsEnabled,
      );
      if (!AppConfig.firebaseCrashlyticsEnabled) return;

      if (!_handlersInstalled) {
        _handlersInstalled = true;
        final FlutterExceptionHandler? previousOnError = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails details) {
          previousOnError?.call(details);
          crashlytics.recordFlutterFatalError(details);
        };
        PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
          crashlytics.recordError(error, stack, fatal: true);
          return true;
        };
      }

      await crashlytics.setCustomKey('app_env', AppConfig.environmentName);
      await crashlytics.setCustomKey(
        'firebase_project',
        Firebase.app().options.projectId,
      );
      await crashlytics.log('Crashlytics initialized');
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        'Firebase Crashlytics unavailable',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<void> _configureAnalytics() async {
    if (!AppConfig.firebaseAnalyticsEnabled) return;

    try {
      final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
      await analytics.setAnalyticsCollectionEnabled(true);
      _analytics = analytics;
      _analyticsObserver = FirebaseAnalyticsObserver(analytics: analytics);
      await analytics.logAppOpen();
    } on Object catch (error, stackTrace) {
      _analytics = null;
      _analyticsObserver = null;
      AppLogger.warning(
        'Firebase Analytics unavailable',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<void> _configurePerformance() async {
    try {
      await FirebasePerformance.instance.setPerformanceCollectionEnabled(
        AppConfig.firebasePerformanceEnabled,
      );
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        'Firebase Performance unavailable',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Associates analytics events with the signed-in account without sharing
  /// the email address. Passing `null` clears the association on sign-out.
  static Future<void> setUserId(String? id) async {
    final FirebaseAnalytics? analytics = _analytics;
    if (analytics == null) return;

    try {
      await analytics.setUserId(id: id);
      await FirebaseCrashlytics.instance.setUserIdentifier(id ?? '');
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        'Could not update Firebase user identifier',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Logs a non-personal product event. Failures are ignored because telemetry
  /// must never interrupt a user flow.
  static Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    final FirebaseAnalytics? analytics = _analytics;
    if (analytics == null) return;

    try {
      await analytics.logEvent(name: name, parameters: parameters);
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        'Could not log Firebase Analytics event',
        error: error,
        stackTrace: stackTrace,
        context: <String, Object?>{'event': name},
      );
    }
  }
}
