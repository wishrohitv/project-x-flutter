import '../../../../core/shared/model/post_model.dart';
import 'collection_model.dart';

/// One page of `GET /collections/<id>`: the collection and some of its
/// posts.
class CollectionPage {
  const CollectionPage({this.collection, this.posts = const []});

  /// Null when the response leaves it out.
  final CollectionModel? collection;
  final List<PostModel> posts;
}
