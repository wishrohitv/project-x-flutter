import 'dart:io';

class UploadPostModel {
  final String? text;
  final File? file;
  final bool isPublic;
  final bool isNsfw;

  UploadPostModel({
    required this.text,
    required this.file,
    this.isPublic = true,
    this.isNsfw = false,
  });
}
