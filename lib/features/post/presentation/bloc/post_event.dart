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
