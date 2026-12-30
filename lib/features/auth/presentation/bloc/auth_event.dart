part of 'auth_bloc.dart';

// Events are plain classes on purpose: Equatable's toString would print
// passwords and codes in debug logs.
@immutable
sealed class AuthEvent {
  const AuthEvent();
}

/// Checks the saved session. The app sends it once at launch and the splash
/// screen sends it again to retry.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// Logs in with a username, or with an email address when [identifier]
/// contains '@'.
final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.identifier, required this.password});

  final String identifier;
  final String password;
}

final class AuthSignupRequested extends AuthEvent {
  const AuthSignupRequested({
    this.name,
    required this.username,
    required this.email,
    required this.password,
    required this.confirmPassword,
    this.country,
  });

  final String? name;
  final String username;
  final String email;
  final String password;
  final String confirmPassword;
  final String? country;
}

/// Emails a verification code to [userId].
final class AuthOtpRequested extends AuthEvent {
  const AuthOtpRequested({required this.userId});

  final int userId;
}

/// Verifies the email address of [userId] with the emailed code.
final class AuthOtpSubmitted extends AuthEvent {
  const AuthOtpSubmitted({required this.userId, required this.otp});

  final int userId;
  final String otp;
}

/// Logs out here, or on every device when [allDevices] is true. The local
/// session is cleared even when the server can't be reached.
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested({this.allDevices = false});

  final bool allDevices;
}

/// Emails a password reset code to the account of [identifier] (a username
/// or an email address).
final class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested({required this.identifier});

  final String identifier;
}

final class AuthPasswordResetSubmitted extends AuthEvent {
  const AuthPasswordResetSubmitted({
    required this.identifier,
    required this.otp,
    required this.password,
    required this.confirmPassword,
  });

  final String identifier;
  final String otp;
  final String password;
  final String confirmPassword;
}
