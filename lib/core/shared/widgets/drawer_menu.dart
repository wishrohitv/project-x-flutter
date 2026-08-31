import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../cubits/app_theme_cubit.dart';
import '../../cubits/app_user_cubit.dart';
import '../../../features/auth/presentation/screens/login_screen.dart';
import '../../../features/profile/presentation/screens/profile_screen.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: BlocBuilder<AppUserCubit, AppUserState>(
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                state is AppUserLoggedInState
                    ? SizedBox(
                        height: 200,
                        child: Row(
                          children: [
                            SizedBox(width: 32.0),
                            Column(
                              spacing: 4.0,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 20.0),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ProfileScreen(
                                          state.userModel.username,
                                        ),
                                      ),
                                    );
                                  },
                                  child: SizedBox(
                                    height: 80.0,
                                    child: FittedBox(
                                      child: CircleAvatar(
                                        backgroundImage:
                                            CachedNetworkImageProvider(
                                              state.userModel.profile_img_url,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  "@${state.userModel.username}",
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  state.userModel.name.toString(),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineLarge,
                                ),
                                // Follower and following
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  spacing: 6.0,
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                "${state.userModel.following_count} ",
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(color: Colors.black),
                                          ),
                                          TextSpan(
                                            text: "Follower",
                                            style: Theme.of(
                                              context,
                                            ).textTheme.labelMedium,
                                          ),
                                        ],
                                      ),
                                    ),

                                    Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                "${state.userModel.follower_count} ",
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(color: Colors.black),
                                          ),
                                          TextSpan(
                                            text: "Follower",
                                            style: Theme.of(
                                              context,
                                            ).textTheme.labelMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : SizedBox(
                        height: 200.0,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 80.0,
                              child: FittedBox(child: CircleAvatar()),
                            ),
                            Text("Guest User"),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LoginScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                "Login to access your profile",
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                Divider(indent: 26.0, endIndent: 26.0),
                ListTile(
                  contentPadding: EdgeInsets.only(left: 26.0),
                  leading: Icon(
                    LucideIcons.user,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),
                  title: Text(
                    "Profile",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  horizontalTitleGap: 16.0,
                  onTap: () {},
                ),
                ListTile(
                  contentPadding: EdgeInsets.only(left: 26.0),
                  leading: Icon(
                    LucideIcons.heart,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),
                  title: Text(
                    "Likes",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  horizontalTitleGap: 16.0,
                  onTap: () {},
                ),
                ListTile(
                  contentPadding: EdgeInsets.only(left: 26.0),
                  leading: Icon(
                    LucideIcons.bookmark,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),

                  title: Text(
                    "Bookmarks",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  onTap: () {},
                ),
                ListTile(
                  contentPadding: EdgeInsets.only(left: 26.0),
                  leading: Icon(
                    LucideIcons.book,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),
                  title: Text(
                    "Collections",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  onTap: () {},
                ),
                ListTile(
                  contentPadding: EdgeInsets.only(left: 26.0),
                  leading: Icon(
                    LucideIcons.bookTemplate,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),
                  title: Text(
                    "Templates",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  onTap: () {},
                ),
                Spacer(),
                Divider(indent: 26.0, endIndent: 26.0),
                ListTile(
                  contentPadding: EdgeInsets.only(left: 26.0, right: 26.0),
                  leading: Icon(
                    LucideIcons.settings,
                    color: Theme.of(context).textTheme.headlineLarge?.color,
                    fontWeight: FontWeight.bold,
                  ),
                  title: Text(
                    "Settings",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  trailing: BlocBuilder<AppThemeCubit, AppThemeState>(
                    builder: (context, state) {
                      return IconButton(
                        onPressed: () {
                          if (state.themeMode == ThemeMode.dark) {
                            context.read<AppThemeCubit>().changeTheme(
                              ThemeMode.light,
                            );
                          } else {
                            context.read<AppThemeCubit>().changeTheme(
                              ThemeMode.dark,
                            );
                          }
                        },
                        icon: Icon(
                          state.themeMode == ThemeMode.dark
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
