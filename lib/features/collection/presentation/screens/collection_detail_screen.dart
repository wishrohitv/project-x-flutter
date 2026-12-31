import 'dart:math' as math;

import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/pagination/paged_list_view.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../../core/shared/widgets/post_card/post_card.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../../domains/user/cubit/user_relations_cubit.dart';
import '../../data/models/collection_model.dart';
import '../cubit/collections_cubit.dart';
import '../widgets/collection_actions.dart';
import '../widgets/collection_menu_button.dart';

/// The posts saved in one collection, with a way to remove each of them.
class CollectionDetailScreen extends StatefulWidget {
  const CollectionDetailScreen({super.key, required this.collectionId});

  final int collectionId;

  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen> {
  static const _pageSize = 20;

  late final CollectionsCubit _collections;
  late final PagedCubit<PostModel> _pager;

  /// Shown in the header. Starts from the tab's copy when there is one, then
  /// follows the server's copy that comes with every page.
  CollectionModel? _collection;
  bool _notFound = false;

  /// Posts removed since the first page. The server's list shifts left by
  /// one for each, so the next page starts that much earlier.
  int _removedSinceRefresh = 0;
  final Set<int> _removing = {};

  @override
  void initState() {
    super.initState();
    _collections = context.read<CollectionsCubit>();
    _collection = _collections.byId(widget.collectionId);
    _pager = createPostPager(
      context.read<PostStoreCubit>(),
      _loadPage,
      pageSize: _pageSize,
    )..load();
  }

  @override
  void dispose() {
    _pager.close();
    super.dispose();
  }

  Future<List<PostModel>> _loadPage(int offset, int limit) async {
    if (offset == 0) _removedSinceRefresh = 0;
    try {
      final page = await _collections.repository.getCollection(
        widget.collectionId,
        limit: limit,
        offset: math.max(0, offset - _removedSinceRefresh),
      );
      final header = page.collection;
      if (mounted && header != null) setState(() => _collection = header);
      return page.posts;
    } on ResourceNotFoundError {
      if (mounted) setState(() => _notFound = true);
      rethrow;
    }
  }

  Future<void> _remove(PostModel post) async {
    if (!_removing.add(post.postId)) return;
    setState(() {});
    final removed = await _collections.removePost(
      widget.collectionId,
      post.postId,
    );
    if (!mounted) return;
    setState(() {
      _removing.remove(post.postId);
      if (!removed) return;
      _removedSinceRefresh++;
      final collection = _collection;
      if (collection != null) {
        _collection = collection.copyWith(
          postCount: math.max(0, collection.postCount - 1),
        );
      }
    });
    if (removed) _pager.removeWhere((item) => item.postId == post.postId);
  }

  void _leave() {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.collections);
    }
  }

  @override
  Widget build(BuildContext context) {
    final collection = _collection;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          collection?.name ?? 'Collection',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (collection != null && !_notFound)
            CollectionMenuButton(
              collection: collection,
              onRenamed: (renamed) => setState(() => _collection = renamed),
              onDeleted: _leave,
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: _notFound
          ? MessageView(
              message: "This collection doesn't exist",
              icon: LucideIcons.folderX,
              actionLabel: 'Back to collections',
              onAction: _leave,
            )
          : _buildPosts(context, collection),
    );
  }

  Widget _buildPosts(BuildContext context, CollectionModel? collection) {
    // Same rules as PostListView: hide deleted posts and blocked authors.
    final deleted = context.select(
      (PostStoreCubit store) => store.state.deleted,
    );
    final blocked = context.select(
      (UserRelationsCubit relations) => relations.state.blocked,
    );
    return PagedListView<PostModel>(
      key: PageStorageKey<String>('collection-${widget.collectionId}'),
      cubit: _pager,
      header: collection == null ? null : _Header(collection: collection),
      emptyMessage: 'No posts in this collection yet',
      emptyIcon: EneftyIcons.archive_book_outline,
      filter: (post) =>
          !deleted.contains(post.postId) &&
          !blocked.contains(post.author.userId),
      separator: const Divider(height: 1, thickness: 0.4),
      itemBuilder: (context, post) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PostCard(post: post),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4),
              child: TextButton.icon(
                onPressed: _removing.contains(post.postId)
                    ? null
                    : () => _remove(post),
                icon: const Icon(EneftyIcons.archive_minus_outline, size: 18),
                label: const Text('Remove from collection'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.collection});

  final CollectionModel collection;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(collection.name, style: textTheme.headlineMedium),
              if (collection.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(collection.description, style: textTheme.bodyMedium),
              ],
              const SizedBox(height: 8),
              Text(
                collectionPostCount(collection.postCount),
                style: textTheme.labelMedium,
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 0.4),
      ],
    );
  }
}
