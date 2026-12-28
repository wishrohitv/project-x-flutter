import 'upload_post_model.dart';

class UploadQouteModel extends UploadPostModel {
  // ignore: non_constant_identifier_names
  final int parent_post_id;
  UploadQouteModel({
    required super.text,
    required super.file,
    required this.parent_post_id,
  });
}
