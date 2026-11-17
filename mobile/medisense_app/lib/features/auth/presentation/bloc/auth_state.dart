import '../../../../core/models/user.dart';

enum AuthStatus { restoring, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.message,
    this.signingOut = false,
  });

  const AuthState.restoring()
    : status = AuthStatus.restoring,
      user = null,
      message = null,
      signingOut = false;

  factory AuthState.authenticated(User user) {
    return AuthState(status: AuthStatus.authenticated, user: user);
  }

  factory AuthState.unauthenticated({String? message}) {
    return AuthState(status: AuthStatus.unauthenticated, message: message);
  }

  final AuthStatus status;
  final User? user;
  final String? message;
  final bool signingOut;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? message,
    bool? signingOut,
    bool clearMessage = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      message: clearMessage ? null : (message ?? this.message),
      signingOut: signingOut ?? this.signingOut,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AuthState &&
        other.status == status &&
        other.user?.id == user?.id &&
        other.user?.name == user?.name &&
        other.user?.timezone == user?.timezone &&
        other.message == message &&
        other.signingOut == signingOut;
  }

  @override
  int get hashCode =>
      Object.hash(status, user?.id, user?.name, message, signingOut);
}
