part of 'collection_bloc.dart';

abstract class CollectionEvent extends Equatable {
  const CollectionEvent();

  @override
  List<Object?> get props => [];
}

class CollectionFetchEvent extends CollectionEvent {
  final String userId;

  const CollectionFetchEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class CollectionCreateEvent extends CollectionEvent {
  final String name;
  final String description;
  final String userId;
  final bool isPublic;

  const CollectionCreateEvent({
    required this.name,
    required this.description,
    required this.userId,
    required this.isPublic,
  });

  @override
  List<Object?> get props => [name, description, userId, isPublic];
}

class CollectionUpdateEvent extends CollectionEvent {
  final String collectionId;
  final String? name;
  final String? description;
  final bool? isPublic;

  const CollectionUpdateEvent({
    required this.collectionId,
    this.name,
    this.description,
    this.isPublic,
  });

  @override
  List<Object?> get props => [collectionId, name, description, isPublic];
}

class CollectionDeleteEvent extends CollectionEvent {
  final String collectionId;

  const CollectionDeleteEvent({required this.collectionId});

  @override
  List<Object?> get props => [collectionId];
}

class CollectionAddPostEvent extends CollectionEvent {
  final String collectionId;
  final String postId;

  const CollectionAddPostEvent({
    required this.collectionId,
    required this.postId,
  });

  @override
  List<Object?> get props => [collectionId, postId];
}

class CollectionRemovePostEvent extends CollectionEvent {
  final String collectionId;
  final String postId;

  const CollectionRemovePostEvent({
    required this.collectionId,
    required this.postId,
  });

  @override
  List<Object?> get props => [collectionId, postId];
}
