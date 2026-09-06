import 'dart:async';

import 'package:bloc/bloc.dart';
import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/data/local_provider/local_storage_provider.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../data/repository/auth_repository.dart';
import 'package:meta/meta.dart';
import '../../../../core/shared/utils/app_errors.dart';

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
    on<AuthLogoutRequestedEvent>(_authLogoutRequested);
    on<AuthOtpGenerateEvent>(_authOtpGenerate);
    on<AuthOtpVerifyEvent>(_authOtpVerify);
  }

  Future<void> _authLoginRequested(
    AuthLoginRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());

    try {
      final email = event.email;
      final password = event.password;
      if (email.isEmpty || password.length < 6) {
        return emit(
          AuthFailureState("Password length must not be less than 6"),
        );
      }
      final data = await _authRepository.login(email, password);

      final accessToken = data["data"]["access_token"] as String;
      final refreshToken = data["data"]["refresh_token"] as String;
      await setTokens(accessToken, refreshToken);
      final storedAccessToken = LocalStorageProvider.getAccessToken;
      final storedRefreshToken = LocalStorageProvider.getRefreshToken;
      if (storedAccessToken == null ||
          storedAccessToken != accessToken ||
          storedRefreshToken != refreshToken) {
        return emit(AuthFailureState("Unable to save your login session"));
      }

      final userModel = await _authRepository.getCurrentUser(storedAccessToken);
      if (userModel == null) {
        return emit(AuthFailureState("Unable to load your account"));
      }
      _appUserCubit.addUser(userModel);
      emit(AuthSuccessState("Logged in successfully"));
    } on UnAuthorizedError catch (e) {
      emit(AuthFailureState(e.error));
    } on BadRequestError catch (e) {
      emit(AuthFailureState(e.error));
    } catch (e) {
      emit(AuthFailureState(errorMessage(e)));
    }
  }

  Future<void> _authSignupRequested(
    AuthSignupRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());
    try {
      final response = await _authRepository.signup(
        name: event.name,
        username: event.username,
        email: event.email,
        password1: event.password1,
        password2: event.password2,
      );

      final userId = response["data"]["id"] as int;
      emit(AuthSignupSuccessState(userId: userId));
    } on AppErrors catch (e) {
      emit(AuthFailureState(e.error));
    } catch (e) {
      emit(AuthFailureState(errorMessage(e)));
    }
  }

  Future<void> setTokens(String accessToken, String refreshToken) async {
    final results = await Future.wait([
      LocalStorageProvider.setAccessToken(accessToken),
      LocalStorageProvider.setRefreshToken(refreshToken),
    ]);
    if (!results.every((saved) => saved)) {
      throw StateError("Unable to save login tokens");
    }
  }

  Future<void> _authOtpGenerate(
    AuthOtpGenerateEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());
    try {
      await _authRepository.generateOtp(event.userIdOrUsername);
      emit(AuthSuccessState("OTP sent successfully"));
    } on AppErrors catch (e) {
      emit(AuthFailureState(e.error));
    } catch (e) {
      emit(AuthFailureState(errorMessage(e)));
    }
  }

  Future<void> _authOtpVerify(
    AuthOtpVerifyEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());
    print("calling");
    try {
      await _authRepository.verifyOtp(event.userIdOrUsername, event.otp);
      emit(AuthSuccessState("OTP verified successfully"));
    } on AppErrors catch (e) {
      emit(AuthFailureState(e.error));
    } catch (e) {
      emit(AuthFailureState(errorMessage(e)));
    }
  }

  FutureOr<void> _checkSessionUser(
    AuthCheckSessionEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final accessToken = LocalStorageProvider.getAccessToken;
      if (accessToken == null) {
        emit(AuthLogoutState());
        return;
      }
      final userModel = await _authRepository.getCurrentUser(accessToken);
      if (userModel != null) {
        _appUserCubit.addUser(userModel);
        emit(AuthSuccessState("Session verified"));
      } else {
        emit(AuthLogoutState());
      }
    } on UnAuthorizedError {
      LocalStorageProvider.clearTokens();
      emit(AuthLogoutState());
    } catch (e) {
      emit(AuthLogoutState());
    }
  }

  Future<void> _authLogoutRequested(
    AuthLogoutRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authRepository.logout(false);
    } catch (_) {
      // Local session cleanup still logs the user out if the server is unavailable.
    } finally {
      await LocalStorageProvider.clearTokens();
      _appUserCubit.removeUser();
      emit(AuthLogoutState());
    }
  }
}
