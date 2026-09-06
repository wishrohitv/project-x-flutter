import 'upload_post_model.dart';

class UploadReplyModel extends UploadPostModel {
  final int parentPostId;
  // ignore: non_constant_identifier_names
  final List<String> post_replying_to;
  UploadReplyModel({
    required super.text,
    required super.file,
    required this.post_replying_to,
    required this.parentPostId,
  });
}
