import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/shared/widgets/c_icon_button.dart';
import '../../bloc/profile_bloc.dart';
import '../widgets/profile_mockup.dart';

class ProfileScreen extends StatefulWidget {
  // Username is required parameter and rest is used for mockup
  final String username;
  final String? name;
  // ignore: non_constant_identifier_names
  final String? profile_img_url;
  const ProfileScreen(
    this.username, {
    super.key,
    this.name,
    // ignore: non_constant_identifier_names
    this.profile_img_url,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<ProfileBloc>().add(
      ProfileFetchEvent(username: widget.username),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileFailureState) {
            return Text("Internet error");
          }
          if (state is ProfileNotFoundState) {
            return Text("No user found");
          }
          if (state is ProfileBannedState) {
            return Text("Account is banned");
          }
          if (state is ProfileSuspendedState) {
            return Text("Account is suspeneded");
          }
          if (state is ProfileSucessState) {
            final profile = state.profileModel;
            return Scaffold(
              primary: true,
              appBar: PreferredSize(
                preferredSize: Size(double.infinity, 310.0),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          height: 80.0,
                          width: double.infinity,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 130.0),
                          child: Column(
                            spacing: 4.0,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "user",
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          decorationStyle:
                                              TextDecorationStyle.wavy,
                                        ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.admin_panel_settings,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  Icon(
                                    Icons.person_2_outlined,
                                    color: Theme.of(context).primaryColorDark,
                                  ),

                                  Spacer(),
                                  OutlinedButton(
                                    onPressed: () {},
                                    style: ButtonStyle(
                                      backgroundColor: WidgetStatePropertyAll(
                                        profile.is_following
                                            ? Colors.redAccent
                                            : Theme.of(context).primaryColor,
                                      ),
                                    ),
                                    child: Text(
                                      profile.is_following
                                          ? "Unfollow"
                                          : "Follow",
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  ),
                                  SizedBox(width: 8.0),
                                ],
                              ),
                            ],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Username
                              Text(
                                "@${profile.username}",
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(fontSize: 16.0),
                              ),
                              SizedBox(height: 4.0),
                              // Name
                              if (profile.name != null)
                                Text(
                                  profile.name ?? "",
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                              // Bio
                              if (profile.bio != null) Text(profile.bio!),
                              SizedBox(height: 6.0),
                              // Follower and following
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                spacing: 6.0,
                                children: [
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "${profile.following_count} ",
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
                                          text: "${profile.follower_count} ",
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
                              SizedBox(height: 6.0),
                              Row(
                                spacing: 6.0,
                                children: [
                                  Row(
                                    spacing: 4.0,
                                    children: [
                                      Icon(
                                        LucideIcons.mapPin,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.labelMedium?.color,
                                        size: 18.0,
                                      ),

                                      Text(
                                        profile.country,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelMedium,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    spacing: 4.0,
                                    children: [
                                      Icon(
                                        LucideIcons.calendar1,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.labelMedium?.color,
                                        size: 18.0,
                                      ),

                                      Text(
                                        "Joined ${DateFormat('dd MMMM yyyy').format(profile.join_date)}",
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelMedium,
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios_outlined,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.labelMedium?.color,
                                        size: 14.0,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 6),
                        TabBar(
                          controller: _tabController,
                          labelPadding: EdgeInsets.all(6.0),
                          dividerColor: Theme.of(context).primaryColor,
                          indicatorColor: Theme.of(context).primaryColor,
                          tabs: [
                            Text(
                              "Posts",
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text(
                              "Replies",
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text(
                              "Templates",
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      top: 60,
                      left: 14,
                      child: SizedBox(
                        height: 70,
                        width: 70,
                        child: CircleAvatar(
                          backgroundImage: CachedNetworkImageProvider(
                            profile.profile_img_url,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4.0,
                      left: 3.0,
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            spacing: 6.0,
                            children: [
                              CIconButton(
                                icon: LucideIcons.arrowLeft,
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                              Spacer(),
                              CIconButton(
                                onPressed: () {},
                                icon: LucideIcons.search,
                              ),
                              CIconButton(
                                onPressed: () {},
                                icon: LucideIcons.moreVertical,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    if (state is ProfileLoadingState)
                      Center(child: CircularProgressIndicator()),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          Center(child: Text("Posts")),
                          Center(child: Text("Replies")),
                          Center(child: Text("Templates")),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return ProfileMockup(
            username: widget.username,
            name: widget.name,
            profile_img_url: widget.profile_img_url,
          );
        },
      ),
    );
  }
}
