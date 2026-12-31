import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../data/models/profile_posts_type.dart';
import '../../data/repositories/profile_repository.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_posts_labels.dart';

/// The signed-in user's bookmarked, liked or template posts.
class UserPostsScreen extends StatelessWidget {
  const UserPostsScreen({super.key, required this.type});

  final ProfilePostsType type;

  @override
  Widget build(BuildContext context) {
    final username = context.select(
      (AppUserCubit appUser) => appUser.user?.username,
    );
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(type.ownListTitle),
      ),
      body: username == null
          ? MessageView(
              message: type.ownListLoginMessage,
              icon: type.icon,
              actionLabel: 'Log in',
              onAction: () => context.push(Routes.login),
            )
          : _UserPostsList(
              key: ValueKey('$username/${type.name}'),
              username: username,
              type: type,
            ),
    );
  }
}

class _UserPostsList extends StatefulWidget {
  const _UserPostsList({super.key, required this.username, required this.type});

  final String username;
  final ProfilePostsType type;

  @override
  State<_UserPostsList> createState() => _UserPostsListState();
}

class _UserPostsListState extends State<_UserPostsList> {
  late final PagedCubit<PostModel> _pager;

  @override
  void initState() {
    super.initState();
    final repository = ProfileRepository();
    _pager = createPostPager(
      context.read<PostStoreCubit>(),
      (offset, limit) => repository.getPosts(
        widget.username,
        widget.type,
        limit: limit,
        offset: offset,
      ),
      pageSize: ProfileRepository.pageSize,
    )..load();
  }

  @override
  void dispose() {
    _pager.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = profileSidePadding(constraints.maxWidth, minimum: 0);
        return PostListView(
          cubit: _pager,
          emptyMessage: widget.type.ownListEmptyMessage,
          emptyIcon: widget.type.icon,
          padding: EdgeInsets.fromLTRB(side, 0, side, 24 + bottomInset),
        );
      },
    );
  }
}
