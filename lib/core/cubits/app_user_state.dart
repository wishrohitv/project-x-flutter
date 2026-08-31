part of 'app_user_cubit.dart';

abstract class AppUserState {}

class AppUserLoggedInState extends AppUserState {
  final UserModel userModel;

  AppUserLoggedInState(this.userModel);
}

class AppUserInitialState extends AppUserState {}
