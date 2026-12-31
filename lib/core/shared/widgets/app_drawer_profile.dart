import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../cubits/app_user_cubit.dart';
import 'app_layout.dart';
import 'user_avatar.dart';

/// Key of the navigation shell's [Scaffold], which owns the app drawer.
final GlobalKey<ScaffoldState> appDrawerScaffoldKey =
    GlobalKey<ScaffoldState>();

/// The leading widget of a tab's app bar: the drawer button on narrow
/// windows, nothing on wide ones (the sidebar has the account menu there).
/// Use with `automaticallyImplyLeading: false`.
Widget? tabBarLeading(BuildContext context) =>
    isWideLayout(context) ? null : const AppDrawerProfile();

/// The signed-in user's avatar (a person icon for guests). Opens the drawer.
/// Hidden on wide windows, where the sidebar replaces the drawer.
class AppDrawerProfile extends StatelessWidget {
  const AppDrawerProfile({super.key});

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) return const SizedBox.shrink();
    final user = context.select((AppUserCubit appUser) => appUser.user);
    return IconButton(
      tooltip: 'Open menu',
      onPressed: () => appDrawerScaffoldKey.currentState?.openDrawer(),
      icon: user == null
          ? const Icon(LucideIcons.circleUser)
          // The tooltip already names the button.
          : ExcludeSemantics(
              child: UserAvatar(
                url: user.profileImgUrl,
                name: user.displayName,
                radius: 16,
              ),
            ),
    );
  }
}
