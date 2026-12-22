import '../utils/json_utils.dart';

enum AlertParameter {
  heartRate('HEART_RATE', 'Denyut Jantung'),
  spo2('SPO2', 'SpO2'),
  temperature('TEMPERATURE', 'Suhu Tubuh'),
  deviceConnection('DEVICE_CONNECTION', 'Koneksi Perangkat');

  const AlertParameter(this.wire, this.label);

  final String wire;
  final String label;

  bool get isConfigurable => this != deviceConnection;

  static AlertParameter parse(Object? value) {
    final normalized = value?.toString().toUpperCase();
    for (final parameter in AlertParameter.values) {
      if (parameter.wire == normalized) return parameter;
    }
    return AlertParameter.deviceConnection;
  }
}

enum AlertStatus {
  unread('UNREAD'),
  read('READ');

  const AlertStatus(this.wire);

  final String wire;

  static AlertStatus parse(Object? value) {
    return value?.toString().toUpperCase() == 'READ'
        ? AlertStatus.read
        : AlertStatus.unread;
  }
}

enum AlertDirection {
  low('LOW'),
  high('HIGH');

  const AlertDirection(this.wire);

  final String wire;

  String get label => this == low ? 'di bawah rentang' : 'di atas rentang';

  static AlertDirection? parse(Object? value) {
    switch (value?.toString().toUpperCase()) {
      case 'LOW':
        return AlertDirection.low;
      case 'HIGH':
        return AlertDirection.high;
      default:
        return null;
    }
  }
}

class AlertModel {
  const AlertModel({
    required this.id,
    this.deviceId,
    this.measurementId,
    required this.parameter,
    this.value,
    this.minValue,
    this.maxValue,
    this.direction,
    required this.status,
    required this.message,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String? deviceId;
  final String? measurementId;
  final AlertParameter parameter;
  final double? value;
  final double? minValue;
  final double? maxValue;
  final AlertDirection? direction;
  final AlertStatus status;
  final String message;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isUnread => status == AlertStatus.unread;

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: asString(json['id']) ?? '',
      deviceId: asString(json['deviceId']),
      measurementId: asString(json['measurementId']),
      parameter: AlertParameter.parse(json['parameter']),
      value: asDouble(json['value']),
      minValue: asDouble(json['minValue']),
      maxValue: asDouble(json['maxValue']),
      direction: AlertDirection.parse(json['direction']),
      status: AlertStatus.parse(json['status']),
      message: asString(json['message']) ?? '',
      createdAt: asDate(json['createdAt']) ?? DateTime.now().toUtc(),
      readAt: asDate(json['readAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'deviceId': deviceId,
      'measurementId': measurementId,
      'parameter': parameter.wire,
      'value': value,
      'minValue': minValue,
      'maxValue': maxValue,
      'direction': direction?.wire,
      'status': status.wire,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
    };
  }

  AlertModel copyWith({AlertStatus? status, DateTime? readAt}) {
    return AlertModel(
      id: id,
      deviceId: deviceId,
      measurementId: measurementId,
      parameter: parameter,
      value: value,
      minValue: minValue,
      maxValue: maxValue,
      direction: direction,
      status: status ?? this.status,
      message: message,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }
}

class AlertConfig {
  const AlertConfig({
    required this.parameter,
    this.minValue,
    this.maxValue,
    required this.enabled,
    this.updatedAt,
  });

  final AlertParameter parameter;
  final double? minValue;
  final double? maxValue;
  final bool enabled;
  final DateTime? updatedAt;

  factory AlertConfig.fromJson(Map<String, dynamic> json) {
    return AlertConfig(
      parameter: AlertParameter.parse(json['parameter']),
      minValue: asDouble(json['minValue']),
      maxValue: asDouble(json['maxValue']),
      enabled: asBool(json['enabled'], fallback: true),
      updatedAt: asDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'parameter': parameter.wire,
      'minValue': minValue,
      'maxValue': maxValue,
      'enabled': enabled,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  AlertConfig copyWith({
    double? minValue,
    double? maxValue,
    bool? enabled,
    bool clearMinValue = false,
    bool clearMaxValue = false,
  }) {
    return AlertConfig(
      parameter: parameter,
      minValue: clearMinValue ? null : (minValue ?? this.minValue),
      maxValue: clearMaxValue ? null : (maxValue ?? this.maxValue),
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt,
    );
  }
}

class PageResult<T> {
  const PageResult({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.total,
  });

  final List<T> items;
  final bool hasMore;
  final String? nextCursor;
  final int? total;
}
