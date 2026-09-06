import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/widgets/dialogs/media_picker_fulldialog.dart';
import '../../../../features/auth/presentation/widgets/c_button.dart';
import '../../../post/presentation/widgets/recent_media_picker.dart';
import '../bloc/profile_bloc.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _countryController;
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    final userState = context.read<AppUserCubit>().state;
    final name = userState is AppUserLoggedInState
        ? userState.userModel.name
        : '';
    _nameController = TextEditingController(text: name ?? '');
    _bioController = TextEditingController(
      text: userState is AppUserLoggedInState
          ? userState.userModel.bio ?? ''
          : '',
    );
    _countryController = TextEditingController(
      text: userState is AppUserLoggedInState
          ? userState.userModel.country
          : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _selectImage(File file) {
    setState(() => _profileImage = file);
  }

  void saveChanges() {
    final name = _nameController.text.trim();
    final bio = _bioController.text.trim();
    final country = _countryController.text.trim();
    if (name.isEmpty ||
        bio.isEmpty ||
        country.isEmpty ||
        _profileImage == null) {
      print(name);
      print(bio);
      print(country);
      print(_profileImage);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You haven\'t made any changes')),
      );
      return;
    }
    context.read<ProfileBloc>().add(
      ProfileUpdateRequestedEvent(
        name: name,
        bio: bio,
        country: country,
        profileImage: _profileImage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    if (userState is! AppUserLoggedInState) {
      return const Scaffold(body: Center(child: Text('Please log in first')));
    }
    final user = userState.userModel;

    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdateSuccessState) {
          context.read<ProfileBloc>().add(
            ProfileFetchEvent(username: user.username),
          );
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Profile updated')));
          context.pop();
        } else if (state is ProfileUpdateFailureState) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit profile'),
          actions: [
            IconButton(
              tooltip: 'Save profile',
              onPressed: () => saveChanges(),
              icon: const Icon(Icons.check),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 58,
                    backgroundImage: _profileImage != null
                        ? FileImage(_profileImage!)
                        : CachedNetworkImageProvider(user.profile_img_url),
                  ),
                  IconButton.filled(
                    tooltip: 'Change profile image',
                    onPressed: () async {
                      await showFullMediaPickerDialog(context, _selectImage);
                    },
                    icon: const Icon(Icons.camera_alt_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            RecentMediaPicker(onSelected: _selectImage),
            const SizedBox(height: 24),
            Text('Name', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Your name'),
            ),
            const SizedBox(height: 12),
            Text('Bio', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _bioController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Your bio'),
            ),
            const SizedBox(height: 12),
            Text('Country', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _countryController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Your country'),
            ),
            const SizedBox(height: 24),
            BlocBuilder<ProfileBloc, ProfileState>(
              builder: (context, state) {
                return CButton(
                  text: 'Save changes',
                  isLoading: state is ProfileUpdatingState,
                  onPressed: () => saveChanges(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
