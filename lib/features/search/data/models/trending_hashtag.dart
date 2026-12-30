import 'package:equatable/equatable.dart';

import '../../../../core/shared/model/json_utils.dart';

/// A hashtag from `GET /trending`: `{"word": "cats", "occur": 12}`.
class TrendingHashtag extends Equatable {
  const TrendingHashtag({required this.word, this.occur = 0});

  /// The tag without `#`.
  final String word;

  /// Number of posts using it.
  final int occur;

  factory TrendingHashtag.fromMap(Map<String, dynamic> map) {
    return TrendingHashtag(
      word: asString(map['word']).trim().replaceFirst(RegExp(r'^#+'), ''),
      occur: asInt(map['occur']),
    );
  }

  @override
  List<Object?> get props => [word, occur];
}
