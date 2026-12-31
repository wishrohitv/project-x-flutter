import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/media/media_picker.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../../../core/shared/utils/validators.dart';
import '../../../../core/shared/widgets/dialogs/confirm_dialog.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../../core/shared/widgets/user_avatar.dart';
import '../../data/models/profile_update.dart';
import '../cubit/edit_profile_cubit.dart';
import '../widgets/profile_header.dart';

/// Edits the signed-in user's name, bio, country and photo.
///
/// Pops with `true` when something was saved.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppUserCubit, AppUserState>(
      // Rebuild only when someone else signs in or out, not after each save.
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          (previous is AppUserLoggedInState &&
              current is AppUserLoggedInState &&
              previous.userModel.userId != current.userModel.userId),
      builder: (context, state) => switch (state) {
        AppUserLoggedInState(:final userModel) => _EditProfileForm(
          key: ValueKey(userModel.userId),
          user: userModel,
        ),
        AppUserCheckingState() => const _PlainScaffold(child: LoadingView()),
        AppUserGuestState() => _PlainScaffold(
          child: MessageView(
            message: 'Log in to edit your profile',
            icon: LucideIcons.user,
            actionLabel: 'Log in',
            onAction: () => context.push(Routes.login),
          ),
        ),
      },
    );
  }
}

class _PlainScaffold extends StatelessWidget {
  const _PlainScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Edit profile'),
      ),
      body: child,
    );
  }
}

class _EditProfileForm extends StatefulWidget {
  const _EditProfileForm({super.key, required this.user});

  /// The signed-in user when the screen opened.
  final UserModel user;

  @override
  State<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<_EditProfileForm> {
  static const _avatarRadius = 48.0;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _bio;
  late final TextEditingController _country;
  late final EditProfileCubit _cubit;

  /// A new photo that hasn't been uploaded yet.
  UploadFile? _photo;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _name = TextEditingController(text: user.name ?? '');
    _bio = TextEditingController(text: user.bio ?? '');
    _country = TextEditingController(text: user.country ?? '');
    for (final controller in [_name, _bio, _country]) {
      controller.addListener(_onTextChanged);
    }
    _cubit = EditProfileCubit(context.read<AppUserCubit>(), user: user);
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _country.dispose();
    _cubit.close();
    super.dispose();
  }

  // Updates the Save buttons as the user types.
  void _onTextChanged() => setState(() {});

  /// The text fields that differ from what the server has.
  ProfileUpdate _changes(UserModel saved) {
    String? changed(TextEditingController field, String? current) {
      final value = field.text.trim();
      return value == (current ?? '').trim() ? null : value;
    }

    return ProfileUpdate(
      name: changed(_name, saved.name),
      bio: changed(_bio, saved.bio),
      country: changed(_country, saved.country),
    );
  }

  bool _hasChanges(UserModel saved) =>
      _photo != null || !_changes(saved).isEmpty;

  Future<void> _pickPhoto(Future<UploadFile?> Function() pick) async {
    if (_picking || _cubit.state.isSaving) return;
    setState(() => _picking = true);
    UploadFile? file;
    try {
      file = await pick();
    } catch (error) {
      showAppSnackBar(errorMessage(error), isError: true);
    }
    if (!mounted) return;
    setState(() => _picking = false);
    if (file == null) return;
    final problem = MediaPicker.validateForProfile(file);
    if (problem != null) {
      showAppSnackBar(problem, isError: true);
      return;
    }
    setState(() => _photo = file);
  }

  Future<void> _save() async {
    final state = _cubit.state;
    if (state.isSaving || !_hasChanges(state.saved)) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await _cubit.save(_changes(state.saved), photo: _photo);
  }

  void _onSaveResult(BuildContext context, EditProfileState state) {
    switch (state.status) {
      case EditProfileStatus.saved:
        showAppSnackBar('Profile updated');
        _leave(saved: true);
      case EditProfileStatus.photoFailed:
        // The text was saved; the photo stays selected so Save retries it.
        showAppSnackBar(
          "Profile saved, but the photo couldn't be uploaded: ${state.error}",
          isError: true,
        );
      case EditProfileStatus.failed:
        showAppSnackBar(
          state.error ?? 'Something went wrong. Please try again.',
          isError: true,
        );
      case EditProfileStatus.editing || EditProfileStatus.saving:
        break;
    }
  }

  void _leave({required bool saved}) {
    if (context.canPop()) {
      context.pop(saved);
    } else {
      context.go(Routes.profile(widget.user.username));
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: 'Discard changes?',
      message: "Your changes haven't been saved.",
      confirmLabel: 'Discard',
      destructive: true,
    );
    if (!discard || !mounted) return;
    // Text may already be saved after a failed photo upload.
    _leave(saved: _cubit.state.saved != widget.user);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditProfileCubit, EditProfileState>(
      bloc: _cubit,
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onSaveResult,
      builder: (context, state) {
        final saving = state.isSaving;
        final canSave = !saving && _hasChanges(state.saved);
        return PopScope<Object?>(
          canPop: !saving && !_hasChanges(state.saved),
          onPopInvokedWithResult: (didPop, result) {
            if (didPop || _cubit.state.isSaving) return;
            _confirmDiscard();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: const Text('Edit profile'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton(
                    onPressed: canSave ? _save : null,
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
            body: Form(
              key: _formKey,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final side = profileSidePadding(constraints.maxWidth);
                  // Not a ListView: every field must stay mounted so the
                  // form can validate all of them.
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(side, 24, side, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: _buildAvatar(state.saved)),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: saving || _picking
                                  ? null
                                  : () => _pickPhoto(MediaPicker.pickImage),
                              icon: const Icon(LucideIcons.image, size: 18),
                              label: const Text('Choose photo'),
                            ),
                            OutlinedButton.icon(
                              onPressed: saving || _picking
                                  ? null
                                  : () => _pickPhoto(
                                      () => MediaPicker.capturePhoto(context),
                                    ),
                              icon: const Icon(LucideIcons.camera, size: 18),
                              label: const Text('Take photo'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _name,
                          readOnly: saving,
                          maxLength: ProfileUpdate.maxNameLength,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            // The name can't be cleared once it is set.
                            if (text.isEmpty &&
                                (state.saved.name ?? '').trim().isNotEmpty) {
                              return 'Enter a name';
                            }
                            return Validators.name(text);
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _bio,
                          readOnly: saving,
                          minLines: 3,
                          maxLines: 6,
                          maxLength: ProfileUpdate.maxBioLength,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Bio',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) => Validators.maxLength(
                            value?.trim(),
                            ProfileUpdate.maxBioLength,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _country,
                          readOnly: saving,
                          maxLength: ProfileUpdate.maxCountryLength,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Country',
                          ),
                          validator: (value) => Validators.maxLength(
                            value?.trim(),
                            ProfileUpdate.maxCountryLength,
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: canSave ? _save : null,
                          child: saving
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Save'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(UserModel saved) {
    final photo = _photo;
    if (photo == null) {
      return UserAvatar(
        url: saved.profileImgUrl,
        name: saved.displayName,
        radius: _avatarRadius,
      );
    }
    return Semantics(
      label: 'New profile photo',
      image: true,
      child: ClipOval(
        child: Image.memory(
          photo.bytes,
          width: _avatarRadius * 2,
          height: _avatarRadius * 2,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) => SizedBox.square(
            dimension: _avatarRadius * 2,
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: const Icon(LucideIcons.image),
            ),
          ),
        ),
      ),
    );
  }
}
