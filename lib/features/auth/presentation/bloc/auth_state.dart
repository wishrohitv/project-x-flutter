part of 'auth_bloc.dart';

@immutable
sealed class AuthState {}

final class AuthInitialState extends AuthState {}

final class AuthLoadingState extends AuthState {}

final class AuthFailureState extends AuthState {
  final String error;

  AuthFailureState(this.error);
}

final class AuthSuccessState extends AuthState {
  final String success;

  AuthSuccessState(this.success);
}

final class AuthLoggedUserState extends AuthState {
  final UserModel userModel;

  AuthLoggedUserState({required this.userModel});
}

final class AuthSignupSuccessState extends AuthState {
  final int userId;

  AuthSignupSuccessState({required this.userId});
}

final class AuthLogoutState extends AuthState {}
