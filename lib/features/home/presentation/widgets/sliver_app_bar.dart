import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';

class HomeSliverAppBar extends StatelessWidget {
  final Widget body;
  final TabController tabController;

  const HomeSliverAppBar({
    super.key,
    required this.body,
    required this.tabController,
  });

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      floatHeaderSlivers: true,
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverAppBar(
          pinned: false,
          floating: true,
          snap: true,
          toolbarHeight: 52,
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppDrawerProfile(),
              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Image.asset("assets/mascots/beluga.png", height: 38),
              ),
            ],
          ),
          // Tab bar lives inside the bottom slot of this SliverAppBar
          // so it floats and snaps independently from the logo bar
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(46),
            child: TabBar(
              isScrollable: true,
              controller: tabController,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(
                  child: Row(
                    children: [
                      Icon(LucideIcons.personStanding500, size: 16),
                      SizedBox(width: 4),
                      Text("For you"),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    children: [
                      Icon(LucideIcons.user500, size: 16),
                      SizedBox(width: 4),
                      Text("Following"),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    children: [
                      Icon(LucideIcons.cakeSlice500Dir, size: 16),
                      SizedBox(width: 4),
                      Text("Templates"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      body: body,
    );
  }
}
