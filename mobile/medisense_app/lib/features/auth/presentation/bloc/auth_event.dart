import '../../../../core/models/user.dart';

abstract class AuthEvent {
  const AuthEvent();
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthSignedIn extends AuthEvent {
  const AuthSignedIn(this.user);

  final User user;
}

class AuthSignedOut extends AuthEvent {
  const AuthSignedOut({this.message});

  final String? message;
}

class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}

class AuthUserUpdated extends AuthEvent {
  const AuthUserUpdated(this.user);

  final User user;
}

class AuthMessageCleared extends AuthEvent {
  const AuthMessageCleared();
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested({this.allSessions = false, this.message});

  final bool allSessions;
  final String? message;
}
