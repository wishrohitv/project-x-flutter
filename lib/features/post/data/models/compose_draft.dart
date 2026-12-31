import '../../../../core/data/networks/upload_file.dart';
import '../../../../core/shared/model/post_model.dart';

/// A reply being written in the reply bar, handed to the full editor when
/// the viewer expands it. Passed as the route's `extra`, so a browser
/// refresh of the editor starts empty.
class ComposeDraft {
  const ComposeDraft({required this.target, this.text = '', this.media});

  /// The post being replied to.
  final PostModel target;
  final String text;
  final UploadFile? media;
}
