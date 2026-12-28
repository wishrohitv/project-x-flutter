part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

final class AuthLoginRequestedEvent extends AuthEvent {
  final String email;
  final String password;

  AuthLoginRequestedEvent(this.email, this.password);
}

final class AuthSignupRequestedEvent extends AuthEvent {
  final String name;
  final String username;
  final String email;
  final String password1;
  final String password2;

  AuthSignupRequestedEvent({
    required this.name,
    required this.username,
    required this.email,
    required this.password1,
    required this.password2,
  });
}

final class AuthCheckSessionEvent extends AuthEvent {}

final class AuthLogoutRequestedEvent extends AuthEvent {}

final class AuthOtpGenerateEvent extends AuthEvent {
  final Map<String, dynamic> userIdOrUsername;

  AuthOtpGenerateEvent(this.userIdOrUsername);
}

final class AuthOtpVerifyEvent extends AuthEvent {
  final Map<String, dynamic> userIdOrUsername;
  final String otp;

  AuthOtpVerifyEvent(this.userIdOrUsername, this.otp);
}
