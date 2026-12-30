import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../data/repositories/profile_repository.dart';

part 'profile_state.dart';

/// One user's profile. Each profile screen creates its own, so opening
/// another profile never changes this one.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required this.username, ProfileRepository? repository})
    : _repository = repository ?? ProfileRepository(),
      super(const ProfileLoading());

  final String username;
  final ProfileRepository _repository;

  bool _started = false;
  bool _busy = false;
  int _revision = 0;

  /// Loads the profile. Later calls do nothing.
  Future<void> load() async {
    if (_started) return;
    _started = true;
    await _fetch();
  }

  /// Tries again after an error.
  Future<void> retry() async {
    if (_busy) return;
    emit(const ProfileLoading());
    await _fetch();
  }

  /// Reloads the profile and keeps the current one on screen meanwhile.
  /// Returns an error message when the reload failed and the old profile is
  /// still shown.
  Future<String?> refresh() async {
    final current = state;
    if (current is! ProfileLoaded) {
      await retry();
      return null;
    }
    if (_busy) return null;
    _busy = true;
    emit(current.copyWith(isRefreshing: true));
    try {
      final user = await _repository.getProfile(username);
      if (!isClosed) emit(ProfileLoaded(user, revision: ++_revision));
      return null;
    } catch (error) {
      if (isClosed) return null;
      final unavailable = _unavailableState(error);
      if (unavailable != null) {
        emit(unavailable);
        return null;
      }
      emit(current.copyWith(isRefreshing: false));
      return errorMessage(error);
    } finally {
      _busy = false;
    }
  }

  Future<void> _fetch() async {
    _busy = true;
    try {
      final user = await _repository.getProfile(username);
      if (!isClosed) emit(ProfileLoaded(user, revision: ++_revision));
    } catch (error) {
      if (!isClosed) {
        emit(_unavailableState(error) ?? ProfileFailure(errorMessage(error)));
      }
    } finally {
      _busy = false;
    }
  }

  static ProfileState? _unavailableState(Object error) {
    if (error is ResourceNotFoundError) return const ProfileNotFound();
    if (error is ForbiddenError) return ProfileUnavailable(error.error);
    return null;
  }
}
