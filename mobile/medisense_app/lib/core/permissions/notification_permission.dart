import 'package:permission_handler/permission_handler.dart';

import '../logging/app_logger.dart';

enum NotificationPermissionState {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  unavailable,
}

/// Checks and requests the notification permission used by FCM alerts.
///
/// Every call is best effort so platforms without a runtime notification
/// permission (older Android versions) keep working.
class NotificationPermissionService {
  const NotificationPermissionService();

  Future<NotificationPermissionState> status() async {
    try {
      return _map(await Permission.notification.status);
    } on Object catch (error) {
      AppLogger.debug('Notification permission status unavailable: $error');
      return NotificationPermissionState.unavailable;
    }
  }

  Future<NotificationPermissionState> request() async {
    try {
      final NotificationPermissionState state = _map(
        await Permission.notification.request(),
      );
      AppLogger.info('Notification permission: ${state.name}');
      return state;
    } on Object catch (error) {
      AppLogger.warning('Notification permission request failed', error: error);
      return NotificationPermissionState.unavailable;
    }
  }

  /// Opens the system settings page; returns `false` when it cannot be opened.
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } on Object catch (error) {
      AppLogger.warning('Could not open app settings', error: error);
      return false;
    }
  }

  NotificationPermissionState _map(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        return NotificationPermissionState.granted;
      case PermissionStatus.permanentlyDenied:
        return NotificationPermissionState.permanentlyDenied;
      case PermissionStatus.restricted:
        return NotificationPermissionState.restricted;
      case PermissionStatus.denied:
        return NotificationPermissionState.denied;
    }
  }
}
