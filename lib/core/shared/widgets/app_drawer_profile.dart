import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/app_user_cubit.dart';

final GlobalKey<ScaffoldState> appDrawerScaffoldKey =
    GlobalKey<ScaffoldState>();

class AppDrawerProfile extends StatelessWidget {
  const AppDrawerProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        appDrawerScaffoldKey.currentState?.openDrawer();
      },
      icon: BlocBuilder<AppUserCubit, AppUserState>(
        builder: (context, state) {
          if (state is AppUserLoggedInState) {
            return CircleAvatar(
              backgroundColor: Colors.transparent,
              backgroundImage: CachedNetworkImageProvider(
                state.userModel.profile_img_url,
              ),
            );
          }
          return const CircleAvatar();
        },
      ),
    );
  }
}
