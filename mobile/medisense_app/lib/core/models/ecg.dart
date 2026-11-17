import '../utils/json_utils.dart';

/// One second of raw AD8232 samples as stored by the backend.
class EcgBatch {
  const EcgBatch({
    required this.id,
    required this.deviceId,
    this.deviceCode,
    required this.messageId,
    this.sequence,
    required this.sampleRate,
    required this.unit,
    required this.samples,
    required this.leadOff,
    required this.measuredAt,
    required this.receivedAt,
  });

  final String id;
  final String deviceId;
  final String? deviceCode;
  final String messageId;
  final int? sequence;
  final int sampleRate;
  final String unit;
  final List<int> samples;
  final bool leadOff;
  final DateTime measuredAt;
  final DateTime receivedAt;

  Duration get duration {
    if (sampleRate <= 0) return Duration.zero;
    return Duration(milliseconds: (samples.length * 1000 / sampleRate).round());
  }

  factory EcgBatch.fromJson(Map<String, dynamic> json) {
    return EcgBatch(
      id: asString(json['id']) ?? '',
      deviceId: asString(json['deviceId']) ?? '',
      deviceCode: asString(json['deviceCode']),
      messageId: asString(json['messageId']) ?? '',
      sequence: asInt(json['sequence']),
      sampleRate: asInt(json['sampleRate']) ?? 250,
      unit: asString(json['unit']) ?? 'adc',
      samples: asIntList(json['samples']),
      leadOff: asBool(json['leadOff']),
      measuredAt: asDate(json['measuredAt']) ?? DateTime.now().toUtc(),
      receivedAt: asDate(json['receivedAt']) ?? DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'deviceId': deviceId,
      'deviceCode': deviceCode,
      'messageId': messageId,
      'sequence': sequence,
      'sampleRate': sampleRate,
      'unit': unit,
      'samples': samples,
      'leadOff': leadOff,
      'measuredAt': measuredAt.toIso8601String(),
      'receivedAt': receivedAt.toIso8601String(),
    };
  }
}

/// Flattened, optionally downsampled window returned by `GET /ecg`.
class EcgWindow {
  const EcgWindow({
    this.deviceId,
    this.deviceCode,
    this.sampleRate,
    required this.unit,
    required this.from,
    required this.to,
    required this.batchCount,
    required this.leadOff,
    required this.downsampled,
    required this.samples,
  });

  final String? deviceId;
  final String? deviceCode;
  final int? sampleRate;
  final String unit;
  final DateTime from;
  final DateTime to;
  final int batchCount;
  final bool leadOff;
  final bool downsampled;
  final List<int> samples;

  bool get isEmpty => samples.isEmpty;

  factory EcgWindow.fromJson(Map<String, dynamic> json) {
    return EcgWindow(
      deviceId: asString(json['deviceId']),
      deviceCode: asString(json['deviceCode']),
      sampleRate: asInt(json['sampleRate']),
      unit: asString(json['unit']) ?? 'adc',
      from: asDate(json['from']) ?? DateTime.now().toUtc(),
      to: asDate(json['to']) ?? DateTime.now().toUtc(),
      batchCount: asInt(json['batchCount']) ?? 0,
      leadOff: asBool(json['leadOff']),
      downsampled: asBool(json['downsampled']),
      samples: asIntList(json['samples']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'deviceId': deviceId,
      'deviceCode': deviceCode,
      'sampleRate': sampleRate,
      'unit': unit,
      'from': from.toIso8601String(),
      'to': to.toIso8601String(),
      'batchCount': batchCount,
      'leadOff': leadOff,
      'downsampled': downsampled,
      'samples': samples,
    };
  }
}
