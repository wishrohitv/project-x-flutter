import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../data/models/ui/upload_post_model.dart';
import '../../data/models/ui/upload_reply_model.dart';
import '../../data/repository/post_repository.dart';
import 'package:meta/meta.dart';

part 'post_event.dart';
part 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final PostRepository _postRepository;
  PostBloc(this._postRepository) : super(PostInitial()) {
    on<PostUploadRequestedEvent>(_postUploadRequestEvent);
    on<PostReplyUploadRequestedEvent>(_postReplyUploadRequestEvent);
    on<PostRepliesFetchRequestedEvent>(_postRepliesFetchRequestEvent);
  }

  FutureOr<void> _postUploadRequestEvent(
    PostUploadRequestedEvent event,
    Emitter<PostState> emit,
  ) async {
    try {
      emit(PostUploadProgessState());
      final uploadModel = event.uploadPostModel;
      await _postRepository.uploadPost({
        "post_title": uploadModel.text?.trim() ?? '',
        "post_visibility": uploadModel.isPublic ? 'true' : 'false',
        "post_tags": '[]',
        "post_replying_to": '[]',
        "age_rating": 'pg13',
      }, uploadModel.file);
      emit(PostUploadSuccessState());
    } catch (e) {
      emit(PostUploadFailureState());
    }
  }

  FutureOr<void> _postReplyUploadRequestEvent(
    PostReplyUploadRequestedEvent event,
    Emitter<PostState> emit,
  ) async {
    try {
      emit(PostUploadProgessState());
      final uploadReplyModel = event.uploadReplyPostModel;

      await _postRepository.uploadPostReply(
        {
          "post_title": uploadReplyModel.text?.trim() ?? '',
          "post_visibility": uploadReplyModel.isPublic ? 'true' : 'false',
          "post_tags": '[]',
          "post_replying_to": jsonEncode(uploadReplyModel.post_replying_to),
          "age_rating": 'pg13',
        },
        uploadReplyModel.file,
        parentPostId: uploadReplyModel.parentPostId,
      );
      emit(PostUploadSuccessState());
    } catch (e) {
      emit(PostUploadFailureState());
    }
  }

  FutureOr<void> _postRepliesFetchRequestEvent(
    PostRepliesFetchRequestedEvent event,
    Emitter<PostState> emit,
  ) async {
    try {
      emit(PostReplyFetchState().copyWith(isPostsLoading: true));
      final replies = await _postRepository.fetchReplies(event.postId);

      emit(
        PostReplyFetchState().copyWith(isPostsLoading: false, posts: replies),
      );
    } catch (e) {
      emit(PostReplyFetchState().copyWith(isPostsLoading: false, posts: []));
    }
  }
}
