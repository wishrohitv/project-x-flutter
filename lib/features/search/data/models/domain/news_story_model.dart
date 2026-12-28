class NewsStoryModel {
  final int id;
  final String title;
  final String? url;
  final String by;
  final int score;
  final int comments;

  const NewsStoryModel({
    required this.id,
    required this.title,
    required this.url,
    required this.by,
    required this.score,
    required this.comments,
  });

  factory NewsStoryModel.fromMap(Map<String, dynamic> map) {
    return NewsStoryModel(
      id: map['id'] as int? ?? 0,
      title: map['title'] as String? ?? 'Untitled story',
      url: map['url'] as String?,
      by: map['by'] as String? ?? 'unknown',
      score: map['score'] as int? ?? 0,
      comments: map['descendants'] as int? ?? 0,
    );
  }
}
