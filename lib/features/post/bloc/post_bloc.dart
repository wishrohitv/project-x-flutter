import 'dart:async';

import 'package:bloc/bloc.dart';
import '../data/models/ui/upload_post_model.dart';
import '../data/repository/post_repository.dart';
import 'package:meta/meta.dart';

part 'post_event.dart';
part 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final PostRepository _postRepository;
  PostBloc(this._postRepository) : super(PostInitial()) {
    on<PostUploadRequestedEvent>(_postUploadRequestEvent);
  }

  FutureOr<void> _postUploadRequestEvent(
    PostUploadRequestedEvent event,
    Emitter<PostState> emit,
  ) {
    try {
      final uploadModel = event.uploadPostModel;
      final data = _postRepository.uplodadPost({
        "post_title": uploadModel.text.toString(),
      }, uploadModel.file);
    } catch (e) {
      emit(PostUploadFailureState());
    }
  }
}
