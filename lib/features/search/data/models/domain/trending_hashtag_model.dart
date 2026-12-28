// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class TrendingHashtagModel {
  final int occur;
  final String word;

  TrendingHashtagModel({required this.occur, required this.word});

  TrendingHashtagModel copyWith({int? occur, String? word}) {
    return TrendingHashtagModel(
      occur: occur ?? this.occur,
      word: word ?? this.word,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'occur': occur, 'word': word};
  }

  factory TrendingHashtagModel.fromMap(Map<String, dynamic> map) {
    return TrendingHashtagModel(
      occur: map['occur'] as int,
      word: map['word'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory TrendingHashtagModel.fromJson(String source) =>
      TrendingHashtagModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'TrendingHashtagModel(occur: $occur, word: $word)';

  @override
  bool operator ==(covariant TrendingHashtagModel other) {
    if (identical(this, other)) return true;

    return other.occur == occur && other.word == word;
  }

  @override
  int get hashCode => occur.hashCode ^ word.hashCode;
}
