import 'package:flutter/material.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../data/models/profile_posts_type.dart';
import 'profile_header.dart';
import 'profile_posts_labels.dart';

/// One tab of posts on a profile, inside the profile's [NestedScrollView].
///
/// The pager comes from [pagerFor] the first time the tab is shown and is
/// loaded once. The tab is kept alive while other tabs are showing.
class ProfilePostsTab extends StatefulWidget {
  const ProfilePostsTab({
    super.key,
    required this.type,
    required this.index,
    required this.controller,
    required this.pagerFor,
    required this.topPadding,
  });

  final ProfilePostsType type;

  /// Position of this tab in [controller].
  final int index;

  final TabController controller;
  final PagedCubit<PostModel> Function(ProfilePostsType type) pagerFor;

  /// Height of the pinned header that overlaps the top of the tab.
  final double topPadding;

  @override
  State<ProfilePostsTab> createState() => _ProfilePostsTabState();
}

class _ProfilePostsTabState extends State<ProfilePostsTab>
    with AutomaticKeepAliveClientMixin {
  late final PagedCubit<PostModel> _pager;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _pager = widget.pagerFor(widget.type);
    _pager.load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        // NestedScrollView scrolls every list attached to its inner
        // controller, including tabs that are kept alive off screen. Only the
        // selected tab's list is attached, so other tabs don't move with it
        // or expand the header early. Switching rebuilds the list, and the
        // PageStorageKey restores its scroll offset.
        final list = KeyedSubtree(
          key: PageStorageKey<String>('profile-tab-${widget.type.name}'),
          child: _PostsList(
            pager: _pager,
            type: widget.type,
            topPadding: widget.topPadding,
          ),
        );
        if (widget.controller.index == widget.index) {
          return KeyedSubtree(key: const ValueKey('selected'), child: list);
        }
        return PrimaryScrollController.none(
          key: const ValueKey('not-selected'),
          child: list,
        );
      },
    );
  }
}

class _PostsList extends StatelessWidget {
  const _PostsList({
    required this.pager,
    required this.type,
    required this.topPadding,
  });

  final PagedCubit<PostModel> pager;
  final ProfilePostsType type;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = profileSidePadding(constraints.maxWidth, minimum: 0);
        // Our own indicator, so the spinner shows below the pinned header.
        return RefreshIndicator(
          edgeOffset: topPadding,
          onRefresh: pager.refresh,
          child: PostListView(
            cubit: pager,
            enableRefresh: false,
            emptyMessage: type.profileEmptyMessage,
            emptyIcon: type.icon,
            padding: EdgeInsets.fromLTRB(
              side,
              topPadding,
              side,
              24 + bottomInset,
            ),
          ),
        );
      },
    );
  }
}
