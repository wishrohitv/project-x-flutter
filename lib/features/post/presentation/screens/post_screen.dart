import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../cubit/post_detail_cubit.dart';
import '../widgets/main_post_view.dart';
import '../widgets/reply_bar.dart';

/// One post with its replies and a reply box (route `/post/:postId`).
class PostScreen extends StatefulWidget {
  const PostScreen({
    super.key,
    required this.postId,
    this.initialPost,
    this.focusReply = false,
  });

  final int postId;

  /// Shown right away while the fresh copy loads.
  final PostModel? initialPost;

  /// Focus the reply box when the screen opens.
  final bool focusReply;

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  late final PostStoreCubit _store;
  late final PostDetailCubit _detail;
  late final PagedCubit<PostModel> _replies;
  final _replyFocus = FocusNode();
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    _store = context.read<PostStoreCubit>();
    _detail = PostDetailCubit(
      store: _store,
      postId: widget.postId,
      initialPost: widget.initialPost,
    );
    _replies = createPostPager(
      _store,
      (offset, limit) => _store.repository.getReplies(
        widget.postId,
        limit: limit,
        offset: offset,
      ),
      pageSize: 20,
    );
    if (_store.state.isDeleted(widget.postId)) {
      _detail.markDeleted();
      return;
    }
    // With a snapshot the replies can load alongside the refresh; without
    // one they wait until the post is known to exist.
    if (_detail.state.post != null) _replies.load();
    _detail.refresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _detail.close();
    _replies.close();
    _replyFocus.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  /// Deleted from the option sheet: leave if this screen is on top,
  /// otherwise show it as unavailable for when the user comes back.
  void _onDeleted() {
    if (_route?.isCurrent ?? true) {
      _close();
    } else {
      _detail.markDeleted();
    }
  }

  Future<void> _refreshAll() async {
    await Future.wait([_detail.refresh(), _replies.refresh()]);
  }

  @override
  Widget build(BuildContext context) {
    final postId = widget.postId;
    return MultiBlocListener(
      listeners: [
        BlocListener<PostStoreCubit, PostStoreState>(
          listenWhen: (previous, current) =>
              !previous.isDeleted(postId) && current.isDeleted(postId),
          listener: (context, state) => _onDeleted(),
        ),
        BlocListener<PostDetailCubit, PostDetailState>(
          bloc: _detail,
          listenWhen: (previous, current) =>
              previous.post == null && current.post != null,
          listener: (context, state) => _replies.load(),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Post'),
          leading: context.canPop()
              ? null
              : IconButton(
                  tooltip: 'Home',
                  onPressed: () => context.go(Routes.home),
                  icon: const Icon(EneftyIcons.home_2_outline),
                ),
        ),
        body: BlocBuilder<PostDetailCubit, PostDetailState>(
          bloc: _detail,
          builder: (context, detail) {
            final reason = detail.unavailableReason;
            if (reason != null) {
              return _UnavailableView(reason: reason, onBack: _close);
            }
            final snapshot = detail.post;
            if (snapshot == null) {
              if (detail.error != null) {
                return ErrorView(
                  message: detail.error!,
                  onRetry: _detail.refresh,
                );
              }
              return const LoadingView();
            }
            return _PostThread(
              snapshot: snapshot,
              replies: _replies,
              replyFocus: _replyFocus,
              focusReply: widget.focusReply,
              onRefresh: _refreshAll,
            );
          },
        ),
      ),
    );
  }
}

/// The post, its replies and the reply bar.
class _PostThread extends StatelessWidget {
  const _PostThread({
    required this.snapshot,
    required this.replies,
    required this.replyFocus,
    required this.focusReply,
    required this.onRefresh,
  });

  final PostModel snapshot;
  final PagedCubit<PostModel> replies;
  final FocusNode replyFocus;
  final bool focusReply;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final post = context.select(
      (PostStoreCubit store) => store.state.resolve(snapshot),
    );
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: PostListView(
              cubit: replies,
              header: MainPostView(
                post: post,
                onReply: replyFocus.requestFocus,
              ),
              emptyMessage: 'No replies yet',
              emptyIcon: EneftyIcons.messages_2_outline,
              padding: const EdgeInsets.only(bottom: 24),
              enableRefresh: false,
            ),
          ),
        ),
        ReplyBar(
          post: post,
          focusNode: replyFocus,
          autofocus: focusReply,
          onReplied: replies.refresh,
        ),
      ],
    );
  }
}

class _UnavailableView extends StatelessWidget {
  const _UnavailableView({required this.reason, required this.onBack});

  final String reason;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              EneftyIcons.info_circle_outline,
              size: 40,
              color: theme.hintColor,
            ),
            const SizedBox(height: 12),
            Text(
              "This post isn't available",
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              reason,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onBack, child: const Text('Go back')),
          ],
        ),
      ),
    );
  }
}
