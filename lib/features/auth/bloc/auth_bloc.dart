import 'dart:async';

import 'package:bloc/bloc.dart';
import '../../../core/cubits/app_user_cubit.dart';
import '../../../core/data/local_provider/local_storage_provider.dart';
import '../../../core/shared/model/user_model.dart';
import '../../../core/shared/utils/app_errors.dart';
import '../data/repository/auth_repository.dart';
import 'package:meta/meta.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final AppUserCubit _appUserCubit;
  AuthBloc(this._authRepository, this._appUserCubit)
    : super(AuthInitialState()) {
    on<AuthLoginRequestedEvent>(_authLoginRequested);
    on<AuthSignupRequestedEvent>(_authSignupRequested);
    on<AuthCheckSessionEvent>(_checkSessionUser);
  }
  @override
  void onChange(Change<AuthState> change) {
    super.onChange(change);
    print(change);
  }

  void _authLoginRequested(
    AuthLoginRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());

    try {
      final email = event.email;
      final password = event.password;
      if (email.isEmpty || password.length < 4) {
        return emit(
          AuthFailureState("Password lenght must not be less than 6"),
        );
      }
      final data = await _authRepository.login(email, password);

      setTokens(data["data"]["access_token"], data["data"]["refresh_token"]);

      add(AuthCheckSessionEvent()); // Dispatch check session event
      emit(AuthSuccessState(data.toString()));
    } on UnAuthorizedError catch (e) {
      emit(AuthFailureState(e.error));
    } on BadRequestError catch (e) {
      emit(AuthFailureState(e.error));
    } catch (e) {
      await Future.delayed(Duration(seconds: 3), () {
        emit(AuthFailureState(e.toString()));
      });
    }
  }

  void _authSignupRequested(
    AuthSignupRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    final name = event.name;
    final username = event.username;
    final email = event.email;
    final password1 = event.password1;
    final password2 = event.password2;
    emit(AuthLoadingState());
    if (username.isEmpty) {
      return emit(AuthFailureState("Username can't be empty"));
    }
    if (email.isEmpty) {
      return emit(AuthFailureState("Email can't be empty"));
    }
    if (password1 != password2) {
      return emit(AuthFailureState("Confirmation password din't match"));
    }
    try {
      final _ = await _authRepository.signup(
        name,
        username,
        email,
        password1,
        password2,
      );
      emit(AuthSuccessState("Account created"));
    } catch (e) {
      emit(AuthFailureState(e.toString()));
    }
  }

  void setTokens(String accessToken, String refreshToken) async {
    LocalStorageProvider.setAccessToken(accessToken);
    LocalStorageProvider.setRefreshToken(refreshToken);
  }

  FutureOr<void> _checkSessionUser(
    AuthCheckSessionEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      if (LocalStorageProvider.getAccessToken == null) return;
      final sessionUser = await _authRepository.getCurrentUser(
        LocalStorageProvider.getAccessToken!,
      );
      if (sessionUser != null) {
        _appUserCubit.addUser(sessionUser);
      }
    } on UnAuthorizedError catch (e) {
      emit(AuthFailureState(e.error));
    }
  }
}
