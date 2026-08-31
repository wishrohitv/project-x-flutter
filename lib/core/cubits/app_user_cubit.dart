import 'package:flutter_bloc/flutter_bloc.dart';

import '../shared/model/user_model.dart';

part 'app_user_state.dart';

class AppUserCubit extends Cubit<AppUserState> {
  AppUserCubit() : super(AppUserInitialState());
  @override
  void onChange(Change<AppUserState> change) {
    super.onChange(change);
  }

  void addUser(UserModel user) {
    emit(AppUserLoggedInState(user));
  }

  void removeUser() {
    emit(AppUserInitialState());
  }
}
