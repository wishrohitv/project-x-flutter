import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/widgets/post_card/main_post_widget.dart';
import '../bloc/profile_bloc.dart';
import '../../data/models/profile_posts_type.dart';

class UserPostsScreen extends StatefulWidget {
  final String title;
  final ProfilePostsType postsType;

  const UserPostsScreen({
    super.key,
    required this.title,
    required this.postsType,
  });

  @override
  State<UserPostsScreen> createState() => _UserPostsScreenState();
}

class _UserPostsScreenState extends State<UserPostsScreen> {
  @override
  void initState() {
    super.initState();
    final userState = context.read<AppUserCubit>().state;
    if (userState is AppUserLoggedInState) {
      context.read<ProfileBloc>().add(
        ProfileFetchEvent(
          username: userState.userModel.username,
          postsType: widget.postsType,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoadingState || state is ProfileInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is! ProfileSucessState) {
            return Center(
              child: Text(
                'Unable to load ${widget.title.toLowerCase()}.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }
          if (state.posts.isEmpty && state.isPostsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.postsType == ProfilePostsType.liked
                        ? LucideIcons.heart
                        : LucideIcons.bookmark,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.postsError.isEmpty
                        ? 'No ${widget.title.toLowerCase()} yet'
                        : state.postsError,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter <= 300 &&
                  !state.isPostsLoading &&
                  state.hasMorePosts) {
                final userState = context.read<AppUserCubit>().state;
                if (userState is AppUserLoggedInState) {
                  context.read<ProfileBloc>().add(
                    ProfilePostsFetchEvent(
                      username: userState.userModel.username,
                      offset: state.posts.length,
                      type: widget.postsType,
                    ),
                  );
                }
              }
              return false;
            },
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: state.posts.length + (state.isPostsLoading ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                if (index == state.posts.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return PostWidget(
                  postModel: state.posts[index],
                  onClick: (_) {},
                );
              },
            ),
          );
        },
      ),
    );
  }
}
