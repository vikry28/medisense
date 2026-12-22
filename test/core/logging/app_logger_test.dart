import 'package:flutter_test/flutter_test.dart';
import 'package:medisense_app/core/logging/app_logger.dart';

void main() {
  test('fingerprint never exposes the full token', () {
    expect(AppLogger.fingerprint(null), '<empty>');
    expect(AppLogger.fingerprint(''), '<empty>');
    expect(AppLogger.fingerprint('abc123'), '***');

    const String token = 'abcd1234567890';
    final String fingerprint = AppLogger.fingerprint(token);

    expect(fingerprint, startsWith('abcd…'));
    expect(fingerprint, contains('(14)'));
    expect(fingerprint, isNot(contains('1234567890')));
  });
}
