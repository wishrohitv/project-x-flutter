part of 'edit_profile_cubit.dart';

enum EditProfileStatus {
  editing,
  saving,

  /// Everything was saved.
  saved,

  /// The text fields were saved but the photo upload failed.
  photoFailed,

  /// Nothing was saved.
  failed,
}

class EditProfileState extends Equatable {
  const EditProfileState({
    required this.saved,
    this.status = EditProfileStatus.editing,
    this.error,
  });

  /// The profile as the server has it now. Form values that differ from it
  /// are unsaved changes.
  final UserModel saved;

  final EditProfileStatus status;

  /// Why the last save failed, safe to show.
  final String? error;

  bool get isSaving => status == EditProfileStatus.saving;

  @override
  List<Object?> get props => [saved, status, error];
}
