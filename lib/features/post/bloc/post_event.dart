part of 'post_bloc.dart';

@immutable
sealed class PostEvent {}

final class PostUploadRequestedEvent extends PostEvent {
  final UploadPostModel uploadPostModel;

  PostUploadRequestedEvent(this.uploadPostModel);
}
