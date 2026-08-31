import 'package:memer_in/features/post/data/models/ui/upload_post_model.dart';

class UploadQouteModel extends UploadPostModel {
  final int parent_post_id;
  UploadQouteModel({
    required super.text,
    required super.file,
    required this.parent_post_id,
  });
}
