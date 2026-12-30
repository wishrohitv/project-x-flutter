import 'package:equatable/equatable.dart';

import '../../../../core/shared/model/json_utils.dart';

/// A named list of saved posts. Only its owner can see it.
class CollectionModel extends Equatable {
  const CollectionModel({
    required this.id,
    required this.name,
    this.description = '',
    this.ownerId = 0,
    required this.createdAt,
    required this.updatedAt,
    this.postCount = 0,
  });

  /// Server limits for the text fields.
  static const maxNameLength = 200;
  static const maxDescriptionLength = 500;

  final int id;
  final String name;

  /// Empty when there is none.
  final String description;

  /// User id of the owner.
  final int ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int postCount;

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    final owner = map['owner'] ?? map['owner_id'] ?? map['user_id'];
    final createdAt = asDateTime(map['created_at']);
    return CollectionModel(
      id: asInt(map['id'] ?? map['collection_id']),
      name: asString(map['name']),
      description: asString(map['description']),
      ownerId: owner is Map
          ? asInt(owner['user_id'] ?? owner['id'])
          : asInt(owner),
      createdAt: createdAt,
      updatedAt: map['updated_at'] == null
          ? createdAt
          : asDateTime(map['updated_at']),
      postCount: asInt(map['post_count']),
    );
  }

  /// The same shape the backend sends, so `fromMap(toMap())` round-trips.
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'owner': ownerId,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'post_count': postCount,
  };

  CollectionModel copyWith({
    String? name,
    String? description,
    DateTime? updatedAt,
    int? postCount,
  }) {
    return CollectionModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      ownerId: ownerId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      postCount: postCount ?? this.postCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    ownerId,
    createdAt,
    updatedAt,
    postCount,
  ];
}
