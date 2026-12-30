import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../cubits/app_user_cubit.dart';
import '../../router/routes.dart';
import '../model/user_model.dart';
import '../utils/format_date.dart';
import 'dialogs/confirm_dialog.dart';
import 'state_views.dart';
import 'user_avatar.dart';

/// The app drawer: who is signed in, their lists, settings and log out.
class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: BlocBuilder<AppUserCubit, AppUserState>(
          builder: (context, state) {
            final user = state is AppUserLoggedInState ? state.userModel : null;
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                switch (state) {
                  AppUserLoggedInState(:final userModel) => _UserHeader(
                    user: userModel,
                  ),
                  AppUserGuestState() => const _GuestHeader(),
                  AppUserCheckingState() => const LoadingView(),
                },
                const Divider(indent: 16, endIndent: 16),
                if (user != null) ...[
                  _DrawerItem(
                    icon: LucideIcons.user,
                    label: 'Profile',
                    onTap: () => _push(context, Routes.profile(user.username)),
                  ),
                  _DrawerItem(
                    icon: LucideIcons.bookmark,
                    label: 'Bookmarks',
                    onTap: () => _push(context, Routes.bookmarks),
                  ),
                  _DrawerItem(
                    icon: LucideIcons.heart,
                    label: 'Liked posts',
                    onTap: () => _push(context, Routes.likedPosts),
                  ),
                  _DrawerItem(
                    icon: LucideIcons.layoutList,
                    label: 'Collections',
                    // A bottom tab, so switch to it instead of pushing.
                    onTap: () => _go(context, Routes.collections),
                  ),
                  _DrawerItem(
                    icon: LucideIcons.layoutTemplate,
                    label: 'Your templates',
                    onTap: () => _push(context, Routes.myTemplates),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                ],
                _DrawerItem(
                  icon: LucideIcons.settings,
                  label: 'Settings',
                  onTap: () => _push(context, Routes.settings),
                ),
                if (user != null)
                  _DrawerItem(
                    icon: LucideIcons.logOut,
                    label: 'Log out',
                    onTap: () => _logOut(context),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Closes the drawer, then pushes [location].
void _push(BuildContext context, String location) {
  final router = GoRouter.of(context);
  Navigator.pop(context);
  router.push(location);
}

/// Closes the drawer, then goes to [location].
void _go(BuildContext context, String location) {
  final router = GoRouter.of(context);
  Navigator.pop(context);
  router.go(location);
}

Future<void> _logOut(BuildContext context) async {
  final auth = context.read<AuthBloc>();
  final confirmed = await showConfirmDialog(
    context,
    title: 'Log out?',
    message: "You'll need to log in again to use your account here.",
    confirmLabel: 'Log out',
  );
  if (!confirmed || !context.mounted) return;
  Navigator.pop(context);
  auth.add(const AuthLogoutRequested());
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final followers = user.followerCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            url: user.profileImgUrl,
            name: user.displayName,
            radius: 32,
            onTap: () => _push(context, Routes.profile(user.username)),
          ),
          const SizedBox(height: 12),
          Text(
            user.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge,
          ),
          Text(
            '@${user.username}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
          const SizedBox(height: 8),
          Text(
            '${formatCount(user.followingCount)} following · '
            '${formatCount(followers)} '
            '${followers == 1 ? 'follower' : 'followers'}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _GuestHeader extends StatelessWidget {
  const _GuestHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "You're browsing as a guest",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _push(context, Routes.login),
            child: const Text('Log in'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _push(context, Routes.signup),
            child: const Text('Create an account'),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
      title: Text(label, style: Theme.of(context).textTheme.titleMedium),
      onTap: onTap,
    );
  }
}
