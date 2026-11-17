import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../config/app_config.dart';

class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    filter: ProductionFilter(),
    level: AppConfig.isProduction ? Level.warning : Level.debug,
    printer: AppConfig.isProduction
        ? SimplePrinter(colors: false, printTime: true)
        : PrettyPrinter(
            methodCount: 2,
            errorMethodCount: 6,
            lineLength: 100,
            colors: kDebugMode,
            printEmojis: false,
            dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
            excludePaths: const <String>[
              'package:logger/',
              'package:medisense_app/core/logging/',
            ],
          ),
  );

  static void debug(String message, {Map<String, Object?>? context}) {
    _logger.d(_withContext(message, context));
  }

  static void info(String message, {Map<String, Object?>? context}) {
    _logger.i(_withContext(message, context));
  }

  static void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? context,
  }) {
    _logger.w(
      _withContext(message, context),
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? context,
  }) {
    _logger.e(
      _withContext(message, context),
      error: error,
      stackTrace: stackTrace,
    );
  }

  static String fingerprint(String? value) {
    if (value == null || value.isEmpty) return '<empty>';
    if (value.length <= 6) return '***';
    return '${value.substring(0, 4)}…(${value.length})';
  }

  static String _withContext(String message, Map<String, Object?>? context) {
    if (context == null || context.isEmpty) return message;
    final String details = context.entries
        .map((MapEntry<String, Object?> entry) => '${entry.key}=${entry.value}')
        .join(', ');
    return '$message | $details';
  }
}
