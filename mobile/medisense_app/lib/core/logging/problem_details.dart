import '../utils/json_utils.dart';
import 'app_exception.dart';

class ProblemDetails {
  const ProblemDetails({
    this.type,
    this.title,
    this.status,
    this.detail,
    this.code,
    this.details,
    this.instance,
    this.requestId,
    this.timestamp,
  });

  final String? type;
  final String? title;
  final int? status;
  final String? detail;
  final String? code;
  final Map<String, dynamic>? details;
  final String? instance;
  final String? requestId;
  final DateTime? timestamp;

  factory ProblemDetails.fromJson(Map<String, dynamic> json) {
    return ProblemDetails(
      type: asString(json['type']),
      title: asString(json['title']),
      status: asInt(json['status']),
      detail: asString(json['detail']),
      code: asString(json['code']),
      details: json['details'] is Map ? asJsonMap(json['details']) : null,
      instance: asString(json['instance']),
      requestId: asString(json['requestId']),
      timestamp: asDate(json['timestamp']),
    );
  }

  AppException toException() {
    return AppException(
      message: detail ?? title ?? 'Request failed.',
      code: code ?? 'UNKNOWN',
      statusCode: status,
      kind: AppErrorKind.api,
      details: details,
    );
  }
}
