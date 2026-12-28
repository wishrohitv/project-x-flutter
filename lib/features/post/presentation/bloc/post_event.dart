part of 'post_bloc.dart';

@immutable
sealed class PostEvent {}

final class PostUploadRequestedEvent extends PostEvent {
  final UploadPostModel uploadPostModel;

  PostUploadRequestedEvent(this.uploadPostModel);
}

final class PostReplyUploadRequestedEvent extends PostEvent {
  final UploadReplyModel uploadReplyPostModel;

  PostReplyUploadRequestedEvent(this.uploadReplyPostModel);
}

final class PostRepliesFetchRequestedEvent extends PostEvent {
  final int postId;
  final int offset;

  final bool reset;

  PostRepliesFetchRequestedEvent({
    required this.postId,
    this.offset = 0,
    this.reset = false,
  });
}
