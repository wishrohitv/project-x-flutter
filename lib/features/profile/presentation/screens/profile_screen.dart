import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/widgets/c_icon_button.dart';
import '../../../../core/shared/widgets/post_card/main_post_widget.dart';
import '../../../../core/router/routes.dart';
import '../../../domains/user/bloc/domain_user_bloc.dart';
import '../bloc/profile_bloc.dart';
import '../../data/models/profile_posts_type.dart';

class ProfileScreen extends StatefulWidget {
  final String username;
  final String? name;
  // ignore: non_constant_identifier_names
  final String? profile_img_url;

  const ProfileScreen(
    this.username, {
    super.key,
    this.name,
    this.profile_img_url,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  bool isInnerScrolled = false;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollController.addListener(listenInnerScrolled);
    context.read<ProfileBloc>().add(
      ProfileFetchEvent(username: widget.username),
    );
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _scrollController.removeListener(listenInnerScrolled);
    _scrollController.dispose();
    super.dispose();
  }

  void listenInnerScrolled() {
    if (!isInnerScrolled && _scrollController.position.pixels > 200) {
      setState(() {
        isInnerScrolled = true;
      });
    } else {
      if (_scrollController.position.pixels <
              _scrollController.positions.last.maxScrollExtent - 200 &&
          isInnerScrolled) {
        setState(() {
          isInnerScrolled = false;
        });
      }
    }
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final type = switch (_tabController.index) {
      1 => ProfilePostsType.replies,
      2 => ProfilePostsType.templates,
      _ => ProfilePostsType.posts,
    };
    final currentState = context.read<ProfileBloc>().state;
    if (currentState is ProfileSucessState && currentState.postsType != type) {
      context.read<ProfileBloc>().add(
        ProfilePostsFetchEvent(
          username: widget.username,
          type: type,
          reset: true,
        ),
      );
    }
  }

  bool _onPostsScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.extentAfter > 300) {
      return false;
    }
    final currentState = context.read<ProfileBloc>().state;
    if (currentState is ProfileSucessState &&
        !currentState.isPostsLoading &&
        currentState.hasMorePosts) {
      context.read<ProfileBloc>().add(
        ProfilePostsFetchEvent(
          username: widget.username,
          offset: currentState.posts.length,
          type: currentState.postsType,
        ),
      );
    }
    return false;
  }

  Widget _buildPostTab(ProfileSucessState state) {
    final posts = state.posts;
    if (posts.isEmpty && state.isPostsLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (posts.isEmpty) {
      return Center(
        child: Text(
          state.postsError.isEmpty ? 'No posts yet' : state.postsError,
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: _onPostsScroll,
      child: ListView.separated(
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        itemCount: posts.length + (state.isPostsLoading ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index == posts.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return PostWidget(postModel: posts[index], onClick: (postModel) {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is ProfileFailureState) {
          return const Scaffold(body: Center(child: Text('Internet error')));
        }
        if (state is ProfileNotFoundState) {
          return const Scaffold(body: Center(child: Text('No user found')));
        }
        if (state is ProfileBannedState) {
          return const Scaffold(body: Center(child: Text('Account is banned')));
        }
        if (state is ProfileSuspendedState) {
          return const Scaffold(
            body: Center(child: Text('Account is suspended')),
          );
        }
        if (state is ProfileSucessState) {
          final profile = state.profileModel;

          return Scaffold(
            body: NestedScrollView(
              controller: _scrollController,
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    pinned: true,
                    floating: true,
                    automaticallyImplyLeading: false,
                    expandedHeight: 316,
                    toolbarHeight: 80,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    titleSpacing: 0,
                    leadingWidth: 0,
                    title: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          CIconButton(
                            icon: LucideIcons.arrowLeft,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          SizedBox(width: 16),

                          AnimatedSlide(
                            offset: isInnerScrolled
                                ? const Offset(0, 0)
                                : const Offset(0, 2),
                            duration: const Duration(milliseconds: 300),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name ?? profile.username,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                                Text(
                                  "${profile.post_count} posts",
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (context.read<AppUserCubit>().state
                                  is AppUserLoggedInState &&
                              (context.read<AppUserCubit>().state
                                          as AppUserLoggedInState)
                                      .userModel
                                      .username ==
                                  profile.username)
                            CIconButton(
                              icon: LucideIcons.pencil,
                              onPressed: () => context.push(Routes.editProfile),
                            ),
                          const SizedBox(width: 8),
                          CIconButton(
                            icon: LucideIcons.search,
                            onPressed: () {},
                          ),
                          const SizedBox(width: 8),
                          CIconButton(
                            icon: LucideIcons.moreVertical,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      stretchModes: [StretchMode.fadeTitle],
                      background: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 120,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.6),
                                  Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.2),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Transform.translate(
                                  offset: const Offset(0, -28),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      CircleAvatar(
                                        radius: 42,
                                        backgroundColor: Theme.of(
                                          context,
                                        ).scaffoldBackgroundColor,
                                        child: CircleAvatar(
                                          radius: 38,
                                          backgroundImage:
                                              CachedNetworkImageProvider(
                                                profile.profile_img_url,
                                              ),
                                        ),
                                      ),
                                      const Spacer(),
                                      BlocBuilder<
                                        DomainUserBloc,
                                        DomainUserState
                                      >(
                                        builder: (context, state) {
                                          return OutlinedButton(
                                            onPressed: () {
                                              if (state.isBlocked) {
                                                context
                                                    .read<DomainUserBloc>()
                                                    .add(
                                                      DomainUserUnfollowRequested(
                                                        profile.user_id,
                                                      ),
                                                    );
                                              } else {
                                                context
                                                    .read<DomainUserBloc>()
                                                    .add(
                                                      DomainUserFollowRequested(
                                                        profile.user_id,
                                                      ),
                                                    );
                                              }
                                            },
                                            style: OutlinedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 18,
                                                    vertical: 10,
                                                  ),
                                              side: BorderSide(
                                                color: Theme.of(
                                                  context,
                                                ).primaryColor,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                            ),
                                            child: Text(
                                              profile.is_following
                                                  ? 'Following'
                                                  : 'Follow',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                // Name
                                Text(
                                  profile.name ?? profile.username,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                                Text(
                                  '@${profile.username}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context).hintColor,
                                      ),
                                ),
                                if (profile.bio != null &&
                                    profile.bio!.isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    profile.bio!,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    _StatChip(
                                      label: 'Followers',
                                      value: profile.follower_count,
                                    ),
                                    const SizedBox(width: 12),
                                    _StatChip(
                                      label: 'Following',
                                      value: profile.following_count,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Wrap(
                                  spacing: 14,
                                  runSpacing: 6,
                                  children: [
                                    _ProfileMeta(
                                      icon: LucideIcons.mapPin,
                                      text: profile.country,
                                    ),
                                    _ProfileMeta(
                                      icon: LucideIcons.calendar,
                                      text:
                                          'Joined ${DateFormat('dd MMM yyyy').format(profile.join_date)}',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _ProfileTabHeaderDelegate(
                      TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        controller: _tabController,
                        labelColor: Theme.of(context).colorScheme.onSurface,
                        unselectedLabelColor: Theme.of(context).hintColor,
                        indicatorColor: Theme.of(context).primaryColor,
                        tabs: const [
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  EneftyIcons.document_text_outline,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text('Posts'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(EneftyIcons.messages_2_outline, size: 18),
                                SizedBox(width: 8),
                                Text('Replies'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(EneftyIcons.element_3_outline, size: 18),
                                SizedBox(width: 8),
                                Text('Templates'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(EneftyIcons.heart_outline, size: 18),
                                SizedBox(width: 8),
                                Text('Liked'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              body: TabBarView(
                controller: _tabController,
                children: [
                  _buildPostTab(state),
                  _buildPostTab(state),
                  _buildPostTab(state),
                  _buildPostTab(state),
                ],
              ),
            ),
          );
        }

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

class _ProfileMeta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ProfileMeta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Theme.of(context).hintColor),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          value.toString(),
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
        ),
      ],
    );
  }
}

class _ProfileTabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _ProfileTabHeaderDelegate(this.tabBar);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}
