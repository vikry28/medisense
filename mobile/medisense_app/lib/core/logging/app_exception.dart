import '../utils/json_utils.dart';

enum AppErrorKind { api, network, timeout, cancelled, unknown }

class AppException implements Exception {
  const AppException({
    required this.message,
    this.code = 'UNKNOWN',
    this.statusCode,
    this.kind = AppErrorKind.unknown,
    this.details,
  });

  final String message;

  final String code;
  final int? statusCode;
  final AppErrorKind kind;
  final Map<String, dynamic>? details;

  factory AppException.network([String? message]) {
    return AppException(
      message: message ?? 'No connection to the MediSense server.',
      code: 'NETWORK_ERROR',
      kind: AppErrorKind.network,
    );
  }

  factory AppException.timeout() {
    return const AppException(
      message: 'The server took too long to respond.',
      code: 'TIMEOUT',
      kind: AppErrorKind.timeout,
    );
  }

  bool get isNetwork => kind == AppErrorKind.network;

  bool get isTimeout => kind == AppErrorKind.timeout;

  bool get isOffline => isNetwork || isTimeout;

  bool get isSessionExpired => const <String>{
    'AUTH_REFRESH_INVALID',
    'AUTH_REFRESH_EXPIRED',
    'AUTH_REFRESH_REUSED',
    'AUTH_UNAUTHORIZED',
    'AUTH_TOKEN_INVALID',
  }.contains(code);

  bool get isEmailNotVerified => code == 'AUTH_EMAIL_NOT_VERIFIED';

  int? get attemptsRemaining => asInt(details?['attemptsRemaining']);

  int? get retryAfterSeconds => asInt(details?['retryAfterSeconds']);

  int? get resendAfterSeconds => asInt(details?['resendAfterSeconds']);

  String? get email => asString(details?['email']);

  String get userMessage {
    switch (code) {
      case 'NETWORK_ERROR':
        return 'Cannot reach the MediSense server. Check your connection and try again.';
      case 'TIMEOUT':
        return 'The server took too long to respond. Try again.';
      case 'AUTH_INVALID_CREDENTIALS':
        return 'Incorrect email or password.';
      case 'AUTH_EMAIL_NOT_VERIFIED':
        return 'Verify your email address before signing in.';
      case 'AUTH_EMAIL_TAKEN':
        return 'An account with this email already exists.';
      case 'AUTH_EMAIL_ALREADY_VERIFIED':
        return 'This email address is already verified.';
      case 'AUTH_OTP_INVALID':
        final left = attemptsRemaining;
        return left == null
            ? 'That verification code is not correct.'
            : 'That verification code is not correct. $left attempt${left == 1 ? '' : 's'} left.';
      case 'AUTH_OTP_EXPIRED':
        return 'That verification code has expired. Request a new one.';
      case 'AUTH_OTP_TOO_MANY_ATTEMPTS':
        return 'Too many invalid attempts. Request a new code.';
      case 'AUTH_OTP_RESEND_TOO_SOON':
        final wait = retryAfterSeconds;
        return wait == null
            ? 'Please wait before requesting another code.'
            : 'Please wait ${wait}s before requesting another code.';
      case 'AUTH_REFRESH_INVALID':
      case 'AUTH_REFRESH_EXPIRED':
      case 'AUTH_REFRESH_REUSED':
      case 'AUTH_UNAUTHORIZED':
      case 'AUTH_TOKEN_INVALID':
        return 'Your session has expired. Please sign in again.';
      case 'DEVICE_PAIRING_CODE_INVALID':
        return 'That pairing code is incorrect.';
      case 'DEVICE_PAIRING_CODE_EXPIRED':
        return 'That pairing code has expired. Generate a new one.';
      case 'DEVICE_ALREADY_PAIRED':
        return 'This device is already paired with an account.';
      case 'DEVICE_NOT_FOUND':
        return 'Device not found or not paired to your account.';
      case 'ALERT_NOT_FOUND':
        return 'That alert no longer exists.';
      case 'RATE_LIMITED':
        return 'Too many requests. Please wait a moment and try again.';
      case 'SERVICE_UNAVAILABLE':
        return 'The server is temporarily unavailable. Try again shortly.';
      case 'INTERNAL_ERROR':
        return 'Something went wrong on the server.';
      case 'VALIDATION_ERROR':
        return message.isNotEmpty && message != 'Request validation failed.'
            ? message
            : 'Please check the highlighted fields.';
      default:
        return message.isNotEmpty ? message : 'Something went wrong.';
    }
  }

  @override
  String toString() => 'AppException($code, status: $statusCode): $message';
}
