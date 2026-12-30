import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../features/domains/posts/cubit/post_store_cubit.dart';
import '../../../../features/domains/user/cubit/user_relations_cubit.dart';
import '../../model/post_model.dart';
import '../../pagination/paged_cubit.dart';
import '../../pagination/paged_list_view.dart';
import 'post_card.dart';

/// Creates a [PagedCubit] for posts that also feeds [PostStoreCubit].
PagedCubit<PostModel> createPostPager(
  PostStoreCubit store,
  PageLoader<PostModel> loader, {
  int pageSize = 20,
}) {
  return PagedCubit<PostModel>(
    loader: loader,
    idOf: (post) => post.postId,
    pageSize: pageSize,
    onPage: store.upsertAll,
  );
}

/// A paginated list of [PostCard]s. Hides deleted posts and posts by
/// blocked users.
class PostListView extends StatelessWidget {
  const PostListView({
    super.key,
    required this.cubit,
    this.emptyMessage = 'No posts yet',
    this.emptyIcon,
    this.header,
    this.padding = const EdgeInsets.only(bottom: 96),
    this.physics,
    this.shrinkWrap = false,
    this.enableRefresh = true,
  });

  final PagedCubit<PostModel> cubit;
  final String emptyMessage;
  final IconData? emptyIcon;
  final Widget? header;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool enableRefresh;

  @override
  Widget build(BuildContext context) {
    final deleted = context.select(
      (PostStoreCubit store) => store.state.deleted,
    );
    final blocked = context.select(
      (UserRelationsCubit relations) => relations.state.blocked,
    );
    return PagedListView<PostModel>(
      cubit: cubit,
      emptyMessage: emptyMessage,
      emptyIcon: emptyIcon,
      header: header,
      padding: padding,
      physics: physics,
      shrinkWrap: shrinkWrap,
      enableRefresh: enableRefresh,
      filter: (post) =>
          !deleted.contains(post.postId) &&
          !blocked.contains(post.author.userId),
      separator: const Divider(height: 1, thickness: 0.4),
      itemBuilder: (context, post) => PostCard(post: post),
    );
  }
}
