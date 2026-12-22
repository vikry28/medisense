import '../utils/json_utils.dart';

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.timezone,
    required this.emailVerified,
    this.hasPassword = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String timezone;
  final bool emailVerified;
  final bool hasPassword;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: asString(json['id']) ?? '',
      name: asString(json['name']) ?? '',
      email: asString(json['email']) ?? '',
      role: asString(json['role']) ?? 'USER',
      timezone: asString(json['timezone']) ?? 'UTC',
      emailVerified: asBool(json['emailVerified']),
      hasPassword: asBool(json['hasPassword'], fallback: true),
      createdAt: asDate(json['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: asDate(json['updatedAt']) ?? DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'timezone': timezone,
      'emailVerified': emailVerified,
      'hasPassword': hasPassword,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return email.isEmpty ? '?' : email[0].toUpperCase();
    }
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  User copyWith({
    String? name,
    String? timezone,
    bool? emailVerified,
    bool? hasPassword,
    DateTime? updatedAt,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email,
      role: role,
      timezone: timezone ?? this.timezone,
      emailVerified: emailVerified ?? this.emailVerified,
      hasPassword: hasPassword ?? this.hasPassword,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final DateTime expiresAt;

  factory AuthTokens.fromJson(Map<String, dynamic> json, {DateTime? now}) {
    final issuedAt = now ?? DateTime.now().toUtc();
    final expiresIn = asInt(json['expiresIn']) ?? 900;
    return AuthTokens(
      accessToken: asString(json['accessToken']) ?? '',
      refreshToken: asString(json['refreshToken']) ?? '',
      tokenType: asString(json['tokenType']) ?? 'Bearer',
      expiresAt: issuedAt.add(Duration(seconds: expiresIn)),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'tokenType': tokenType,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  bool expiresWithin(Duration window, {DateTime? now}) {
    final reference = now ?? DateTime.now().toUtc();
    return expiresAt.isBefore(reference.add(window));
  }
}

class AuthSession {
  const AuthSession({required this.user, required this.tokens});

  final User user;
  final AuthTokens tokens;
}
