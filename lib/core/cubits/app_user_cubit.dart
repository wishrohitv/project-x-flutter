import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../shared/model/user_model.dart';

part 'app_user_state.dart';

/// The signed-in user, shared by the whole app.
class AppUserCubit extends Cubit<AppUserState> {
  AppUserCubit() : super(const AppUserCheckingState());

  UserModel? get user {
    final current = state;
    return current is AppUserLoggedInState ? current.userModel : null;
  }

  bool get isLoggedIn => state is AppUserLoggedInState;

  bool isCurrentUser(String username) => user?.username == username;

  void setUser(UserModel user) => emit(AppUserLoggedInState(user));

  void setGuest() => emit(const AppUserGuestState());

  void setChecking() => emit(const AppUserCheckingState());

  /// Applies [update] to the signed-in user, for example after a profile edit.
  void updateUser(UserModel Function(UserModel user) update) {
    final current = user;
    if (current != null) emit(AppUserLoggedInState(update(current)));
  }
}
