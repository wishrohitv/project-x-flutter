import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/widgets/post_card/post_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';
import '../../data/repositories/search_repository.dart';

/// Posts using #[tag]. Works for guests.
class HashtagScreen extends StatefulWidget {
  const HashtagScreen({super.key, required this.tag});

  /// The tag, with or without the leading `#`.
  final String tag;

  @override
  State<HashtagScreen> createState() => _HashtagScreenState();
}

class _HashtagScreenState extends State<HashtagScreen> {
  final _repository = SearchRepository();
  late final String _tag = widget.tag.trim().replaceFirst(RegExp(r'^#+'), '');
  late final PagedCubit<PostModel> _pager;

  @override
  void initState() {
    super.initState();
    _pager = createPostPager(
      context.read<PostStoreCubit>(),
      (offset, limit) =>
          _repository.hashtagPosts(_tag, limit: limit, offset: offset),
      pageSize: SearchRepository.maxPageSize,
    );
    if (_tag.isNotEmpty) _pager.load();
  }

  @override
  void dispose() {
    _pager.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text('#$_tag', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: _tag.isEmpty
          ? const MessageView(
              message: 'This hashtag is empty',
              icon: LucideIcons.hash,
            )
          : PostListView(
              key: PageStorageKey<String>('hashtag-$_tag'),
              cubit: _pager,
              emptyMessage: 'No posts with #$_tag yet',
              emptyIcon: LucideIcons.hash,
            ),
    );
  }
}
