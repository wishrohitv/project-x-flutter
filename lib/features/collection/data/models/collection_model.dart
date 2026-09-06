class CollectionModel {
  final String id;
  final String name;
  final String description;
  final String userId;
  final int postCount;
  final bool isPublic;
  final DateTime createdAt;
  final DateTime updatedAt;

  CollectionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.userId,
    required this.postCount,
    required this.isPublic,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    return CollectionModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      userId: map['user_id'] as String? ?? map['owner_id'] as String? ?? '',
      postCount: (map['post_count'] as int?) ?? 0,
      isPublic: (map['is_public'] as bool?) ?? true,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'user_id': userId,
      'post_count': postCount,
      'is_public': isPublic,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  CollectionModel copyWith({
    String? id,
    String? name,
    String? description,
    String? userId,
    int? postCount,
    bool? isPublic,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      postCount: postCount ?? this.postCount,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
