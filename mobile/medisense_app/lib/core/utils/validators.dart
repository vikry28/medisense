final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
final RegExp _authIdentifierPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final RegExp _deviceCodePattern = RegExp(r'^[A-Za-z0-9_-]{3,64}$');
final RegExp _otpPattern = RegExp(r'^\d{6}$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email address.';
  if (email.length > 255) return 'Email must be 255 characters or fewer.';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address.';
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Enter your password.';
  if (password.length < 8) return 'Password must be at least 8 characters.';
  if (password.length > 128) return 'Password must be 128 characters or fewer.';
  if (!password.contains(RegExp(r'[A-Za-z]'))) {
    return 'Password must contain at least one letter.';
  }
  if (!password.contains(RegExp(r'\d'))) {
    return 'Password must contain at least one digit.';
  }
  return null;
}

String? validatePasswordConfirmation(String? value, String password) {
  if ((value ?? '').isEmpty) return 'Confirm your password.';
  if (value != password) return 'Passwords do not match.';
  return null;
}

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Enter your name.';
  if (name.length < 2) return 'Name must be at least 2 characters.';
  if (name.length > 100) return 'Name must be 100 characters or fewer.';
  return null;
}

String? validateOtp(String? value) {
  final otp = value?.trim() ?? '';
  if (otp.isEmpty) return 'Enter the 6-digit code.';
  if (!_otpPattern.hasMatch(otp)) return 'The code must be exactly 6 digits.';
  return null;
}

String? validateDeviceCode(String? value) {
  final code = value?.trim() ?? '';
  if (code.isEmpty) return 'Enter the device code.';
  if (!_deviceCodePattern.hasMatch(code)) {
    return 'Use 3–64 letters, numbers, hyphens or underscores.';
  }
  return null;
}

String? validatePairingCode(String? value, {required bool required}) {
  final code = value?.trim() ?? '';
  if (code.isEmpty) {
    return required ? 'Enter the 6-digit pairing code.' : null;
  }
  if (!_otpPattern.hasMatch(code)) return 'The pairing code must be 6 digits.';
  return null;
}

String? validateRequired(String? value, {String message = 'Required.'}) {
  if ((value ?? '').trim().isEmpty) return message;
  return null;
}

/// Indonesian auth-screen validation copy, kept here with the other validators
/// so the auth feature does not need its own utils folder.
String? validateAuthIdentifier(String? value) {
  final String identifier = value?.trim() ?? '';
  if (identifier.isEmpty) {
    return 'Email wajib diisi';
  }
  if (!_authIdentifierPattern.hasMatch(identifier)) {
    return 'Masukkan alamat email yang valid';
  }
  return null;
}

String? validateAuthPassword(String? value) {
  if ((value ?? '').length < 8) return 'Kata sandi minimal 8 karakter';
  return null;
}

String? validateAuthName(String? value) {
  if ((value ?? '').trim().isEmpty) return 'Nama lengkap wajib diisi';
  return null;
}

String? validateAuthEmail(String? value) {
  if (!_authIdentifierPattern.hasMatch((value ?? '').trim())) {
    return 'Alamat email tidak valid';
  }
  return null;
}

String? validateAuthPasswordConfirmation(String? value, String password) {
  if (value != password) return 'Konfirmasi kata sandi tidak cocok';
  return null;
}
