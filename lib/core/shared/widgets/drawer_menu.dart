import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/cubits/app_theme_cubit.dart';
import '../../../core/cubits/app_user_cubit.dart';
import '../../../core/router/routes.dart';
import '../../../features/auth/presentation/bloc/auth_bloc.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: BlocBuilder<AppUserCubit, AppUserState>(
        builder: (context, state) {
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ──────────────────────────────────────────────
                if (state is AppUserLoggedInState)
                  _LoggedInHeader(state: state)
                else
                  _GuestHeader(),

                const Divider(indent: 26, endIndent: 26),

                // ── Nav items ───────────────────────────────────────────
                if (state is AppUserLoggedInState)
                  _DrawerTile(
                    icon: LucideIcons.user,
                    label: "Profile",
                    onTap: () {
                      final username = state.userModel.username;
                      Navigator.pop(context);
                      context.push(Routes.profile(username));
                    },
                  ),

                _DrawerTile(
                  icon: LucideIcons.heart,
                  label: "Likes",
                  onTap: () {
                    Navigator.pop(context);
                    context.push(Routes.likedPosts);
                  },
                ),
                _DrawerTile(
                  icon: LucideIcons.bookmark,
                  label: "Bookmarks",
                  onTap: () {
                    Navigator.pop(context);
                    context.push(Routes.bookmarks);
                  },
                ),
                _DrawerTile(
                  icon: LucideIcons.layoutList,
                  label: "Collections",
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                _DrawerTile(
                  icon: LucideIcons.bookTemplate,
                  label: "Templates",
                  onTap: () {},
                ),

                const Spacer(),
                const Divider(indent: 26, endIndent: 26),

                if (state is AppUserLoggedInState)
                  _DrawerTile(
                    icon: LucideIcons.logOut,
                    label: "Log out",
                    onTap: () {
                      Navigator.pop(context);
                      context.read<AuthBloc>().add(AuthLogoutRequestedEvent());
                    },
                  ),

                // ── Settings + theme toggle ──────────────────────────────
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 26),
                  leading: Icon(
                    LucideIcons.settings,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                  ),
                  title: Text(
                    "Settings",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  trailing: BlocBuilder<AppThemeCubit, AppThemeState>(
                    builder: (context, themeState) {
                      return IconButton(
                        onPressed: () {
                          context.read<AppThemeCubit>().changeTheme(
                            themeState.themeMode == ThemeMode.dark
                                ? ThemeMode.light
                                : ThemeMode.dark,
                          );
                        },
                        icon: Icon(
                          themeState.themeMode == ThemeMode.dark
                              ? LucideIcons.lightbulb
                              : Icons.dark_mode,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LoggedInHeader extends StatelessWidget {
  final AppUserLoggedInState state;
  const _LoggedInHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final user = state.userModel;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              context.push(Routes.profile(user.username));
            },
            child: CircleAvatar(
              radius: 32,
              backgroundImage: CachedNetworkImageProvider(user.profile_img_url),
            ),
          ),
          const SizedBox(height: 8),
          if (user.name != null)
            Text(user.name!, style: Theme.of(context).textTheme.headlineMedium),
          Text(
            "@${user.username}",
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "${user.following_count} ",
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    TextSpan(
                      text: "Following",
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "${user.follower_count} ",
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    TextSpan(
                      text: "Followers",
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ],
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
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(radius: 32),
          const SizedBox(height: 8),
          Text("Guest", style: Theme.of(context).textTheme.headlineMedium),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              context.go(Routes.login);
            },
            child: Text(
              "Log in to access your profile →",
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 26),
      leading: Icon(
        icon,
        color: Theme.of(context).textTheme.headlineLarge?.color,
      ),
      title: Text(label, style: Theme.of(context).textTheme.headlineMedium),
      horizontalTitleGap: 16,
      onTap: onTap,
    );
  }
}
