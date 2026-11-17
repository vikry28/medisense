import 'package:flutter_test/flutter_test.dart';
import 'package:medisense_app/core/models/alert.dart';
import 'package:medisense_app/core/models/ecg.dart';
import 'package:medisense_app/core/models/measurement.dart';
import 'package:medisense_app/core/models/user.dart';

void main() {
  test('User parses the API shape and initials', () {
    final User user = User.fromJson(<String, dynamic>{
      'id': 'user-1',
      'name': 'Ada Lovelace',
      'email': 'ada@example.com',
      'role': 'USER',
      'timezone': 'Asia/Jakarta',
      'emailVerified': true,
      'createdAt': '2026-01-01T00:00:00.000Z',
      'updatedAt': '2026-01-02T00:00:00.000Z',
    });

    expect(user.emailVerified, isTrue);
    expect(user.timezone, 'Asia/Jakarta');
    expect(user.initials, 'AL');
  });

  test('AuthTokens derives expiry from expiresIn', () {
    final AuthTokens tokens = AuthTokens.fromJson(<String, dynamic>{
      'accessToken': 'access',
      'refreshToken': 'refresh',
      'tokenType': 'Bearer',
      'expiresIn': 900,
    }, now: DateTime.utc(2026, 1, 1));

    expect(tokens.expiresAt, DateTime.utc(2026, 1, 1, 0, 15));
    expect(
      tokens.expiresWithin(
        const Duration(minutes: 20),
        now: DateTime.utc(2026, 1, 1),
      ),
      isTrue,
    );
  });

  test('EcgWindow handles an empty window', () {
    final EcgWindow window = EcgWindow.fromJson(<String, dynamic>{
      'sampleRate': null,
      'unit': 'adc',
      'from': '2026-01-01T00:00:00.000Z',
      'to': '2026-01-01T00:01:00.000Z',
      'batchCount': 0,
      'leadOff': false,
      'downsampled': false,
      'samples': <int>[],
    });

    expect(window.sampleRate, isNull);
    expect(window.isEmpty, isTrue);
  });

  test('AlertModel parses status, direction and message', () {
    final AlertModel alert = AlertModel.fromJson(<String, dynamic>{
      'id': 'alert-1',
      'deviceId': 'device-1',
      'parameter': 'SPO2',
      'value': 88,
      'minValue': 90,
      'maxValue': 100,
      'direction': 'LOW',
      'status': 'UNREAD',
      'message': 'SpO2 dropped below the configured minimum.',
      'createdAt': '2026-01-01T00:00:00.000Z',
    });

    expect(alert.parameter, AlertParameter.spo2);
    expect(alert.status, AlertStatus.unread);
    expect(alert.direction, AlertDirection.low);
    expect(alert.isUnread, isTrue);
  });

  test('Measurement parses nullable vitals and signal quality', () {
    final Measurement measurement = Measurement.fromJson(<String, dynamic>{
      'id': 'measurement-1',
      'deviceId': 'device-1',
      'messageId': 'message-1',
      'heartRate': 72,
      'spo2': null,
      'temperature': 36.7,
      'signalQuality': 'FAIR',
      'measuredAt': '2026-01-01T00:00:00.000Z',
      'receivedAt': '2026-01-01T00:00:01.000Z',
    });

    expect(measurement.heartRate, 72);
    expect(measurement.spo2, isNull);
    expect(measurement.signalQuality, SignalQuality.fair);
  });
}
