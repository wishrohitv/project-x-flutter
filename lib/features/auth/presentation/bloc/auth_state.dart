part of 'auth_bloc.dart';

/// The request that an [AuthInProgress] or [AuthFailure] state belongs to.
/// [AuthBloc] is shared by every auth screen, so each screen reacts only to
/// its own requests.
enum AuthAction {
  startup,
  login,
  signup,
  otpRequest,
  otpSubmit,
  logout,
  passwordResetRequest,
  passwordResetSubmit,
}

/// The outcome of the latest auth request. Who is signed in lives in
/// [AppUserCubit]; these states only drive the auth screens.
@immutable
sealed class AuthState extends Equatable {
  const AuthState();

  /// Whether [action] is running.
  bool isLoading(AuthAction action) => switch (this) {
    AuthInProgress(action: final running) => running == action,
    _ => false,
  };

  @override
  List<Object?> get props => const [];
}

/// Nothing has run yet.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthInProgress extends AuthState {
  const AuthInProgress(this.action);

  final AuthAction action;

  @override
  List<Object?> get props => [action];
}

/// [action] failed. [message] is safe to show.
final class AuthFailure extends AuthState {
  const AuthFailure(this.action, this.message);

  final AuthAction action;
  final String message;

  @override
  List<Object?> get props => [action, message];
}

/// The startup session check couldn't finish (offline, rate limited or a
/// server error). The saved session is kept and [AppUserCubit] stays in its
/// checking state, so the splash screen shows [message] and a retry button.
final class AuthStartupFailure extends AuthState {
  const AuthStartupFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// A user is signed in and [AppUserCubit] has their profile. The router
/// moves on by itself.
final class AuthSignedIn extends AuthState {
  const AuthSignedIn();
}

/// Nobody is signed in: there was no usable saved session, or the user
/// logged out.
final class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

/// The password was right but the email address isn't verified yet. The
/// login screen opens the code screen; the bloc keeps the tokens until then.
final class AuthVerificationRequired extends AuthState {
  const AuthVerificationRequired({
    required this.userId,
    required this.username,
  });

  final int userId;
  final String username;

  @override
  List<Object?> get props => [userId, username];
}

/// The account was created. It has no session until the email is verified
/// and the user logs in.
final class AuthSignedUp extends AuthState {
  const AuthSignedUp({required this.userId, required this.username});

  final int userId;
  final String username;

  @override
  List<Object?> get props => [userId, username];
}

/// A verification code was emailed to [userId].
final class AuthCodeSent extends AuthState {
  const AuthCodeSent(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}

/// The email address of [userId] is verified and the user logs in next. When
/// the code screen was opened from the login screen, the bloc signs in
/// straight away and emits [AuthSignedIn] instead.
final class AuthEmailVerified extends AuthState {
  const AuthEmailVerified(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}

/// A password reset code was emailed to the account of [identifier].
final class AuthResetCodeSent extends AuthState {
  const AuthResetCodeSent(this.identifier);

  final String identifier;

  @override
  List<Object?> get props => [identifier];
}

/// The password of [identifier] was changed and every device was signed out.
final class AuthPasswordUpdated extends AuthState {
  const AuthPasswordUpdated(this.identifier);

  final String identifier;

  @override
  List<Object?> get props => [identifier];
}
