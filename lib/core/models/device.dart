import '../utils/json_utils.dart';

enum DeviceStatus {
  online,
  offline;

  String get wire => name.toUpperCase();

  String get label => this == online ? 'Online' : 'Offline';

  static DeviceStatus parse(Object? value) {
    return value?.toString().toUpperCase() == 'ONLINE' ? online : offline;
  }
}

class Device {
  const Device({
    required this.id,
    required this.deviceCode,
    required this.name,
    required this.type,
    required this.status,
    this.firmwareVersion,
    this.lastSeenAt,
    this.assignedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String deviceCode;
  final String name;
  final String type;
  final DeviceStatus status;
  final String? firmwareVersion;
  final DateTime? lastSeenAt;
  final DateTime? assignedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOnline => status == DeviceStatus.online;

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: asString(json['id']) ?? '',
      deviceCode: asString(json['deviceCode']) ?? '',
      name: asString(json['name']) ?? '',
      type: asString(json['type']) ?? 'ESP32',
      status: DeviceStatus.parse(json['status']),
      firmwareVersion: asString(json['firmwareVersion']),
      lastSeenAt: asDate(json['lastSeenAt']),
      assignedAt: asDate(json['assignedAt']),
      createdAt: asDate(json['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: asDate(json['updatedAt']) ?? DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'deviceCode': deviceCode,
      'name': name,
      'type': type,
      'status': status.wire,
      'firmwareVersion': firmwareVersion,
      'lastSeenAt': lastSeenAt?.toIso8601String(),
      'assignedAt': assignedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Keeps negotiated fields that a mutation response may omit (for example
  /// `assignedAt` is absent from `PATCH /devices/:id`).
  Device merge(Device other) {
    return Device(
      id: other.id.isEmpty ? id : other.id,
      deviceCode: other.deviceCode.isEmpty ? deviceCode : other.deviceCode,
      name: other.name.isEmpty ? name : other.name,
      type: other.type,
      status: other.status,
      firmwareVersion: other.firmwareVersion ?? firmwareVersion,
      lastSeenAt: other.lastSeenAt ?? lastSeenAt,
      assignedAt: other.assignedAt ?? assignedAt,
      createdAt: other.createdAt,
      updatedAt: other.updatedAt,
    );
  }

  Device copyWith({String? name, DeviceStatus? status, DateTime? lastSeenAt}) {
    return Device(
      id: id,
      deviceCode: deviceCode,
      name: name ?? this.name,
      type: type,
      status: status ?? this.status,
      firmwareVersion: firmwareVersion,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      assignedAt: assignedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class DeviceStatusEvent {
  const DeviceStatusEvent({
    required this.deviceId,
    required this.deviceCode,
    required this.status,
    this.lastSeenAt,
  });

  final String deviceId;
  final String deviceCode;
  final DeviceStatus status;
  final DateTime? lastSeenAt;

  factory DeviceStatusEvent.fromJson(Map<String, dynamic> json) {
    return DeviceStatusEvent(
      deviceId: asString(json['deviceId']) ?? '',
      deviceCode: asString(json['deviceCode']) ?? '',
      status: DeviceStatus.parse(json['status']),
      lastSeenAt: asDate(json['lastSeenAt']),
    );
  }
}
