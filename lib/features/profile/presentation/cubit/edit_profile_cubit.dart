import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/shared/media/media_picker.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../data/models/profile_update.dart';
import '../../data/repositories/profile_repository.dart';

part 'edit_profile_state.dart';

/// Saves edits to the signed-in user's profile and copies what was saved to
/// [AppUserCubit], so the drawer and other screens show it right away.
class EditProfileCubit extends Cubit<EditProfileState> {
  /// [user] is the signed-in user when editing starts.
  EditProfileCubit(
    this._appUser, {
    required UserModel user,
    ProfileRepository? repository,
  }) : _repository = repository ?? ProfileRepository(),
       super(EditProfileState(saved: user));

  final AppUserCubit _appUser;
  final ProfileRepository _repository;

  /// Sends the changed text fields, then the new [photo], then reloads the
  /// profile to learn the new photo URL. Stops at the first text failure;
  /// a photo failure after the text was saved ends in
  /// [EditProfileStatus.photoFailed].
  Future<void> save(ProfileUpdate update, {UploadFile? photo}) async {
    if (state.isSaving || (update.isEmpty && photo == null)) return;
    emit(
      EditProfileState(saved: state.saved, status: EditProfileStatus.saving),
    );

    final problem =
        update.validate() ??
        (photo == null ? null : MediaPicker.validateForProfile(photo));
    if (problem != null) {
      _finish(EditProfileStatus.failed, state.saved, error: problem);
      return;
    }

    var saved = state.saved;
    if (!update.isEmpty) {
      try {
        await _repository.updateProfile(update);
      } catch (error) {
        _finish(EditProfileStatus.failed, saved, error: errorMessage(error));
        return;
      }
      saved = saved.copyWith(
        name: update.name,
        bio: update.bio,
        country: update.country,
      );
    }

    if (photo != null) {
      try {
        await _repository.updateProfileImage(photo);
      } catch (error) {
        final textSaved = !update.isEmpty;
        if (textSaved) _syncAppUser(saved);
        _finish(
          textSaved ? EditProfileStatus.photoFailed : EditProfileStatus.failed,
          saved,
          error: errorMessage(error),
        );
        return;
      }
      try {
        final fresh = await _repository.getProfile(saved.username);
        saved = saved.copyWith(
          name: fresh.name,
          bio: fresh.bio ?? '',
          country: fresh.country ?? '',
          profileImgUrl: fresh.profileImgUrl,
        );
      } catch (_) {
        // The photo was saved. Its URL arrives with the next profile load.
      }
    }

    _syncAppUser(saved);
    _finish(EditProfileStatus.saved, saved);
  }

  void _syncAppUser(UserModel saved) {
    _appUser.updateUser((user) {
      if (user.userId != saved.userId) return user;
      return user.copyWith(
        name: saved.name,
        bio: saved.bio ?? '',
        country: saved.country ?? '',
        profileImgUrl: saved.profileImgUrl,
      );
    });
  }

  void _finish(EditProfileStatus status, UserModel saved, {String? error}) {
    if (isClosed) return;
    emit(EditProfileState(saved: saved, status: status, error: error));
  }
}
