import '../utils/json_utils.dart';

enum SignalQuality {
  good,
  fair,
  poor;

  String get wire => name.toUpperCase();

  String get label {
    switch (this) {
      case SignalQuality.good:
        return 'Sinyal baik';
      case SignalQuality.fair:
        return 'Sinyal cukup';
      case SignalQuality.poor:
        return 'Sinyal buruk';
    }
  }

  static SignalQuality parse(Object? value) {
    switch (value?.toString().toUpperCase()) {
      case 'GOOD':
        return SignalQuality.good;
      case 'FAIR':
        return SignalQuality.fair;
      default:
        return SignalQuality.poor;
    }
  }
}

class Measurement {
  const Measurement({
    required this.id,
    required this.deviceId,
    this.userId,
    required this.messageId,
    this.sequence,
    this.heartRate,
    this.spo2,
    this.temperature,
    required this.signalQuality,
    required this.measuredAt,
    required this.receivedAt,
  });

  final String id;
  final String deviceId;
  final String? userId;
  final String messageId;
  final int? sequence;
  final int? heartRate;
  final int? spo2;
  final double? temperature;
  final SignalQuality signalQuality;
  final DateTime measuredAt;
  final DateTime receivedAt;

  bool get hasVitals =>
      heartRate != null || spo2 != null || temperature != null;

  factory Measurement.fromJson(Map<String, dynamic> json) {
    return Measurement(
      id: asString(json['id']) ?? '',
      deviceId: asString(json['deviceId']) ?? '',
      userId: asString(json['userId']),
      messageId: asString(json['messageId']) ?? '',
      sequence: asInt(json['sequence']),
      heartRate: asInt(json['heartRate']),
      spo2: asInt(json['spo2']),
      temperature: asDouble(json['temperature']),
      signalQuality: SignalQuality.parse(json['signalQuality']),
      measuredAt: asDate(json['measuredAt']) ?? DateTime.now().toUtc(),
      receivedAt: asDate(json['receivedAt']) ?? DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'deviceId': deviceId,
      'userId': userId,
      'messageId': messageId,
      'sequence': sequence,
      'heartRate': heartRate,
      'spo2': spo2,
      'temperature': temperature,
      'signalQuality': signalQuality.wire,
      'measuredAt': measuredAt.toIso8601String(),
      'receivedAt': receivedAt.toIso8601String(),
    };
  }
}

enum MeasurementParameter {
  heartRate('HEART_RATE', 'Denyut Jantung', 'bpm', 0),
  spo2('SPO2', 'SpO2', '%', 0),
  temperature('TEMPERATURE', 'Suhu Tubuh', '°C', 2);

  const MeasurementParameter(this.wire, this.label, this.unit, this.decimals);

  final String wire;
  final String label;
  final String unit;
  final int decimals;

  double? valueOf(Measurement measurement) {
    switch (this) {
      case MeasurementParameter.heartRate:
        return measurement.heartRate?.toDouble();
      case MeasurementParameter.spo2:
        return measurement.spo2?.toDouble();
      case MeasurementParameter.temperature:
        return measurement.temperature;
    }
  }

  double? seriesValueOf(SeriesPoint point) {
    switch (this) {
      case MeasurementParameter.heartRate:
        return point.heartRate;
      case MeasurementParameter.spo2:
        return point.spo2;
      case MeasurementParameter.temperature:
        return point.temperature;
    }
  }

  static MeasurementParameter parse(Object? value) {
    final normalized = value?.toString().toUpperCase();
    for (final parameter in MeasurementParameter.values) {
      if (parameter.wire == normalized) return parameter;
    }
    return MeasurementParameter.heartRate;
  }
}

class SeriesPoint {
  const SeriesPoint({
    required this.bucket,
    this.heartRate,
    this.spo2,
    this.temperature,
    required this.sampleCount,
  });

  final DateTime bucket;
  final double? heartRate;
  final double? spo2;
  final double? temperature;
  final int sampleCount;

  factory SeriesPoint.fromJson(Map<String, dynamic> json) {
    return SeriesPoint(
      bucket: asDate(json['bucket']) ?? DateTime.now().toUtc(),
      heartRate: asDouble(json['heartRate']),
      spo2: asDouble(json['spo2']),
      temperature: asDouble(json['temperature']),
      sampleCount: asInt(json['sampleCount']) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bucket': bucket.toIso8601String(),
      'heartRate': heartRate,
      'spo2': spo2,
      'temperature': temperature,
      'sampleCount': sampleCount,
    };
  }
}
