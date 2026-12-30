part of 'app_user_cubit.dart';

sealed class AppUserState extends Equatable {
  const AppUserState();

  @override
  List<Object?> get props => [];
}

/// The startup session check hasn't finished yet.
final class AppUserCheckingState extends AppUserState {
  const AppUserCheckingState();
}

/// Nobody is signed in. Public screens are still available.
final class AppUserGuestState extends AppUserState {
  const AppUserGuestState();
}

final class AppUserLoggedInState extends AppUserState {
  const AppUserLoggedInState(this.userModel);

  final UserModel userModel;

  @override
  List<Object?> get props => [userModel];
}
