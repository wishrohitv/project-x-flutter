import 'package:memer_in/features/post/data/models/ui/upload_post_model.dart';

class UploadReplyModel extends UploadPostModel {
  final int post_id;
  UploadReplyModel({
    required super.text,
    required super.file,
    required this.post_id,
  });
}
