import '../../../core/models/device.dart';

class PairingCode {
  const PairingCode({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;
}

abstract class DevicesRepository {
  Future<List<Device>> list();

  Future<List<Device>?> cached();

  Future<Device> pair({
    required String deviceCode,
    String? pairingCode,
    String? name,
  });

  Future<Device> rename({required String deviceId, required String name});

  Future<void> unpair(String deviceId);

  Future<PairingCode> generatePairingCode(String deviceId);

  Stream<DeviceStatusEvent> get statusEvents;
}
