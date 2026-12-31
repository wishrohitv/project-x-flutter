import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/pagination/paged_list_view.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../../domains/posts/data/post_repository.dart';

/// People who liked, reposted, bookmarked or quoted a post
/// (route `/post/:postId/:kind`).
class PostEngagementScreen extends StatefulWidget {
  const PostEngagementScreen({
    super.key,
    required this.postId,
    required this.kind,
  });

  final int postId;
  final PostEngagementKind kind;

  @override
  State<PostEngagementScreen> createState() => _PostEngagementScreenState();
}

class _PostEngagementScreenState extends State<PostEngagementScreen> {
  late final PagedCubit<UserSummary> _users;

  @override
  void initState() {
    super.initState();
    final repository = context.read<PostStoreCubit>().repository;
    _users = PagedCubit<UserSummary>(
      loader: (offset, limit) => repository.getEngagement(
        widget.postId,
        widget.kind,
        limit: limit,
        offset: offset,
      ),
      idOf: (user) => user.userId ?? user.username,
      // The backend returns at most 19 people a page.
      pageSize: 19,
    );
    _users.load();
  }

  @override
  void dispose() {
    _users.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(widget.kind.title),
      ),
      body: PagedListView<UserSummary>(
        cubit: _users,
        emptyMessage: 'No one yet',
        emptyIcon: EneftyIcons.profile_2user_outline,
        padding: const EdgeInsets.only(bottom: 24),
        itemBuilder: (context, user) => UserTile(user: user),
      ),
    );
  }
}
