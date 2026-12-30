import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../../data/models/home_feed_type.dart';

/// Floating, snapping app bar of the home screen with the feed tabs.
/// Use it as the header sliver of a [NestedScrollView].
class HomeSliverAppBar extends StatelessWidget {
  const HomeSliverAppBar({
    super.key,
    required this.tabController,
    required this.onRefresh,
  });

  final TabController tabController;

  /// Reloads the current tab. Mouse users on the web can't pull to refresh
  /// easily, so the app bar has a button for it.
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      automaticallyImplyLeading: false,
      toolbarHeight: 52,
      leading: const AppDrawerProfile(),
      centerTitle: true,
      title: ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child: Image.asset(
          'assets/mascots/beluga.png',
          height: 38,
          semanticLabel: 'memer.in',
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Refresh',
          onPressed: onRefresh,
          icon: const Icon(LucideIcons.refreshCw),
        ),
        const SizedBox(width: 4),
      ],
      bottom: TabBar(
        controller: tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        tabs: [for (final type in HomeFeedType.values) _tab(type)],
      ),
    );
  }

  static Tab _tab(HomeFeedType type) {
    final (icon, label) = switch (type) {
      HomeFeedType.forYou => (LucideIcons.personStanding500, 'For you'),
      HomeFeedType.following => (LucideIcons.user500, 'Following'),
      HomeFeedType.templates => (LucideIcons.cakeSlice500Dir, 'Templates'),
    };
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16), const SizedBox(width: 4), Text(label)],
      ),
    );
  }
}
