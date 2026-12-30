import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/data/networks/api_client.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../data/models/auth_session.dart';
import '../../data/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Logs people in and out and runs signup, email verification and password
/// reset. Provide one for the whole app.
///
/// It never navigates: the router follows [AppUserCubit], and each auth
/// screen reacts to the states of its own requests.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  /// Callers pass `repository:`, `appUser:` and optionally `api:`.
  AuthBloc({required this._repository, required this._appUser, ApiClient? api})
    : _api = api ?? ApiClient.instance,
      super(const AuthInitial()) {
    // droppable(): a second tap while the same request runs is ignored.
    on<AuthStarted>(_onStarted, transformer: droppable());
    on<AuthLoginRequested>(_onLoginRequested, transformer: droppable());
    on<AuthSignupRequested>(_onSignupRequested, transformer: droppable());
    on<AuthOtpRequested>(_onOtpRequested, transformer: droppable());
    on<AuthOtpSubmitted>(_onOtpSubmitted, transformer: droppable());
    on<AuthLogoutRequested>(_onLogoutRequested, transformer: droppable());
    on<AuthPasswordResetRequested>(
      _onPasswordResetRequested,
      transformer: droppable(),
    );
    on<AuthPasswordResetSubmitted>(
      _onPasswordResetSubmitted,
      transformer: droppable(),
    );
    _sessionExpiredSubscription = _api.onSessionExpired.listen(
      (_) => _onSessionExpired(),
    );
  }

  final AuthRepository _repository;
  final AppUserCubit _appUser;
  final ApiClient _api;
  late final StreamSubscription<void> _sessionExpiredSubscription;

  /// Tokens from a login whose email address isn't verified yet. They stay
  /// in memory until the code is verified, because the backend rejects every
  /// request that carries an unverified account's token, even public ones.
  AuthSession? _pendingSession;

  /// True while logging out, which clears the session on purpose.
  bool _loggingOut = false;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    if (!_api.hasSession) {
      _appUser.setGuest();
      emit(const AuthSignedOut());
      return;
    }
    emit(const AuthInProgress(AuthAction.startup));
    try {
      _appUser.setUser(await _repository.getCurrentUser());
      emit(const AuthSignedIn());
    } catch (error) {
      if (_isRejectedSession(error)) {
        await _api.clearSession();
        _appUser.setGuest();
        emit(const AuthSignedOut());
      } else {
        // Offline, rate limited or a server error: keep the session and let
        // the splash screen offer a retry.
        emit(AuthStartupFailure(errorMessage(error)));
      }
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress(AuthAction.login));
    _pendingSession = null;
    final AuthSession session;
    try {
      session = await _repository.login(
        identifier: event.identifier,
        password: event.password,
      );
    } catch (error) {
      emit(AuthFailure(AuthAction.login, errorMessage(error)));
      return;
    }
    try {
      await _signIn(session);
      emit(const AuthSignedIn());
    } on AccountNotVerifiedError {
      _pendingSession = session;
      emit(
        AuthVerificationRequired(
          userId: session.userId,
          username: session.username,
        ),
      );
    } catch (error) {
      emit(AuthFailure(AuthAction.login, errorMessage(error)));
    }
  }

  Future<void> _onSignupRequested(
    AuthSignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress(AuthAction.signup));
    try {
      final user = await _repository.signup(
        name: event.name,
        username: event.username,
        email: event.email,
        password: event.password,
        confirmPassword: event.confirmPassword,
        country: event.country,
      );
      emit(
        AuthSignedUp(
          userId: user.userId,
          username: user.username.isEmpty
              ? event.username.trim()
              : user.username,
        ),
      );
    } catch (error) {
      emit(AuthFailure(AuthAction.signup, errorMessage(error)));
    }
  }

  Future<void> _onOtpRequested(
    AuthOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress(AuthAction.otpRequest));
    try {
      await _repository.sendVerificationCode(event.userId);
      emit(AuthCodeSent(event.userId));
    } catch (error) {
      if (_isAlreadyVerified(error)) {
        await _finishVerification(event.userId, emit);
      } else {
        emit(AuthFailure(AuthAction.otpRequest, errorMessage(error)));
      }
    }
  }

  Future<void> _onOtpSubmitted(
    AuthOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress(AuthAction.otpSubmit));
    try {
      await _repository.verifyEmail(userId: event.userId, otp: event.otp);
    } catch (error) {
      if (!_isAlreadyVerified(error)) {
        emit(AuthFailure(AuthAction.otpSubmit, errorMessage(error)));
        return;
      }
    }
    await _finishVerification(event.userId, emit);
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress(AuthAction.logout));
    _loggingOut = true;
    _pendingSession = null;
    try {
      await _repository.logout(allDevices: event.allDevices);
    } catch (error) {
      // Logging out works offline too: the local session is cleared below.
      debugPrint('Logout request failed: $error');
    }
    await _api.clearSession();
    _loggingOut = false;
    _appUser.setGuest();
    emit(const AuthSignedOut());
  }

  Future<void> _onPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress(AuthAction.passwordResetRequest));
    final identifier = event.identifier.trim();
    try {
      await _repository.requestPasswordReset(identifier);
      emit(AuthResetCodeSent(identifier));
    } catch (error) {
      emit(AuthFailure(AuthAction.passwordResetRequest, errorMessage(error)));
    }
  }

  Future<void> _onPasswordResetSubmitted(
    AuthPasswordResetSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress(AuthAction.passwordResetSubmit));
    final identifier = event.identifier.trim();
    try {
      await _repository.resetPassword(
        identifier: identifier,
        otp: event.otp,
        password: event.password,
        confirmPassword: event.confirmPassword,
      );
      // The reset signed out every device, so a pending login is void too.
      _pendingSession = null;
      emit(AuthPasswordUpdated(identifier));
    } catch (error) {
      emit(AuthFailure(AuthAction.passwordResetSubmit, errorMessage(error)));
    }
  }

  /// Saves [session] and loads its user. When that fails the session is
  /// cleared again, so nothing is left half signed in. An unverified
  /// account's token must not stay saved either: it breaks public pages.
  Future<void> _signIn(AuthSession session) async {
    try {
      await _api.saveSession(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      _appUser.setUser(await _repository.getCurrentUser());
    } catch (_) {
      await _api.clearSession();
      rethrow;
    }
  }

  /// Signs in with the pending session when it belongs to [userId], which
  /// means the code screen was opened from the login screen. Otherwise the
  /// user logs in next.
  Future<void> _finishVerification(int userId, Emitter<AuthState> emit) async {
    final session = _pendingSession;
    _pendingSession = null;
    if (session == null || session.userId != userId) {
      emit(AuthEmailVerified(userId));
      return;
    }
    try {
      await _signIn(session);
      emit(const AuthSignedIn());
    } catch (error) {
      // The email is verified, so logging in again finishes the job.
      debugPrint('Sign-in after email verification failed: $error');
      emit(AuthEmailVerified(userId));
    }
  }

  void _onSessionExpired() {
    // Logging out clears the session on purpose, and a guest has no session
    // to lose (for example while a login is still loading the user).
    if (_loggingOut || _appUser.state is AppUserGuestState) return;
    _appUser.setGuest();
    showAppSnackBar('Your session expired. Log in again.');
  }

  /// The saved session can't be used: it was revoked, the account is not
  /// verified ([AccountNotVerifiedError] is a [ForbiddenError]), suspended,
  /// banned or deleted.
  static bool _isRejectedSession(Object error) =>
      error is UnAuthorizedError ||
      error is ForbiddenError ||
      error is ResourceNotFoundError;

  static bool _isAlreadyVerified(Object error) =>
      error is BadRequestError &&
      error.error.toLowerCase().contains('already verified');

  @override
  Future<void> close() async {
    await _sessionExpiredSubscription.cancel();
    return super.close();
  }
}
