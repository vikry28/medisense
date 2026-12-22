import 'package:flutter_test/flutter_test.dart';
import 'package:medisense_app/core/utils/validators.dart';

void main() {
  group('validateEmail', () {
    test('accepts a normal address', () {
      expect(validateEmail('ada@example.com'), isNull);
    });

    test('rejects empty, malformed and overly long addresses', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('not-an-email'), isNotNull);
      expect(validateEmail('${'a' * 251}@x.io'), isNotNull);
    });
  });

  group('validatePassword', () {
    test('accepts a password with a letter and a digit', () {
      expect(validatePassword('medisense1'), isNull);
    });

    test('rejects short and single-class passwords', () {
      expect(validatePassword('short1'), isNotNull);
      expect(validatePassword('onlyletters'), isNotNull);
      expect(validatePassword('12345678'), isNotNull);
    });
  });

  group('validatePasswordConfirmation', () {
    test('requires an exact match', () {
      expect(validatePasswordConfirmation('', 'secret123'), isNotNull);
      expect(validatePasswordConfirmation('secret124', 'secret123'), isNotNull);
      expect(validatePasswordConfirmation('secret123', 'secret123'), isNull);
    });
  });

  group('validateDeviceCode', () {
    test('accepts codes with letters, numbers, hyphens and underscores', () {
      expect(validateDeviceCode('MS-01_A'), isNull);
    });

    test('rejects spaces and short codes', () {
      expect(validateDeviceCode('MS 01'), isNotNull);
      expect(validateDeviceCode('ab'), isNotNull);
    });
  });

  group('validatePairingCode', () {
    test('allows an empty code when optional', () {
      expect(validatePairingCode('', required: false), isNull);
      expect(validatePairingCode('', required: true), isNotNull);
    });

    test('requires exactly six digits', () {
      expect(validatePairingCode('123456', required: true), isNull);
      expect(validatePairingCode('12345', required: true), isNotNull);
    });
  });

  group('validateOtp', () {
    test('accepts six digits only', () {
      expect(validateOtp('012345'), isNull);
      expect(validateOtp('12345'), isNotNull);
      expect(validateOtp('12345a'), isNotNull);
    });
  });
}
