import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';

class HomeSliverAppBar extends StatelessWidget {
  final Widget body;
  final TabController tabController;
  final ScrollController scrollController;
  const HomeSliverAppBar({
    super.key,
    required this.body,
    required this.tabController,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      body: body, // Listview.bulider
      controller: scrollController,
      floatHeaderSlivers: true,
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        topBar(context),
        tabBar(context, tabController),
      ],
    );
  }
}

// Top bar
SliverAppBar topBar(BuildContext context) {
  return SliverAppBar(
    toolbarHeight: 50,
    automaticallyImplyLeading: false,
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppDrawerProfile(),
        ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: Image.asset("assets/mascots/beluga.png", height: 40),
        ),
      ],
    ),
  );
}

// Tabs
SliverAppBar tabBar(BuildContext context, TabController tabController) {
  return SliverAppBar(
    floating: true,
    toolbarHeight: 20.0,
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: false,
    flexibleSpace: Align(
      alignment: Alignment.bottomCenter,
      child: TabBar(
        isScrollable: true,
        controller: tabController,
        tabAlignment: TabAlignment.center,
        tabs: const [
          Tab(
            child: Row(
              spacing: 2.0,
              children: [Icon(LucideIcons.personStanding500), Text("For you")],
            ),
          ),
          Tab(
            child: Row(
              spacing: 2.0,
              children: [Icon(LucideIcons.user500), Text("Following")],
            ),
          ),
          Tab(
            child: Row(
              spacing: 2.0,
              children: [Icon(LucideIcons.cakeSlice500Dir), Text("Templates")],
            ),
          ),
        ],
      ),
    ),
  );
}
