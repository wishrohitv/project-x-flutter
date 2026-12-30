import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../domains/posts/cubit/post_store_cubit.dart';

part 'post_detail_state.dart';

/// Loads the post shown on the post screen and stores fresh copies in
/// [PostStoreCubit].
///
/// Starts from the snapshot the caller passed (or the store's copy) so the
/// screen shows something right away.
class PostDetailCubit extends Cubit<PostDetailState> {
  PostDetailCubit({
    required PostStoreCubit store,
    required this.postId,
    PostModel? initialPost,
  }) : _store = store,
       super(
         PostDetailState(
           post:
               store.state.posts[postId] ??
               (initialPost?.postId == postId ? initialPost : null),
         ),
       );

  final PostStoreCubit _store;
  final int postId;

  /// Fetches the post. With a snapshot on screen, only "not found" and "no
  /// access" replace it; other errors keep it.
  Future<void> refresh() async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final post = await _store.repository.getPost(postId);
      if (isClosed) return;
      _store.upsert(post);
      emit(PostDetailState(post: post));
    } on ResourceNotFoundError catch (error) {
      _markUnavailable(error.error);
    } on ForbiddenError catch (error) {
      _markUnavailable(error.error);
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, error: errorMessage(error)));
    }
  }

  /// The post was deleted while it was open.
  void markDeleted() => _markUnavailable('This post was deleted.');

  void _markUnavailable(String reason) {
    if (isClosed) return;
    emit(PostDetailState(post: state.post, unavailableReason: reason));
  }
}
