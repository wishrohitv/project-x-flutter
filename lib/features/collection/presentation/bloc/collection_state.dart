part of 'collection_bloc.dart';

abstract class CollectionState extends Equatable {
  const CollectionState();

  @override
  List<Object?> get props => [];
}

class CollectionInitial extends CollectionState {
  const CollectionInitial();
}

class CollectionLoading extends CollectionState {
  const CollectionLoading();
}

class CollectionLoaded extends CollectionState {
  final List<CollectionModel> collections;

  const CollectionLoaded({required this.collections});

  @override
  List<Object?> get props => [collections];
}

class CollectionError extends CollectionState {
  final String message;

  const CollectionError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CollectionCreated extends CollectionState {
  final CollectionModel collection;

  const CollectionCreated({required this.collection});

  @override
  List<Object?> get props => [collection];
}

class CollectionUpdated extends CollectionState {
  final CollectionModel collection;

  const CollectionUpdated({required this.collection});

  @override
  List<Object?> get props => [collection];
}

class CollectionDeleted extends CollectionState {
  final String collectionId;

  const CollectionDeleted({required this.collectionId});

  @override
  List<Object?> get props => [collectionId];
}

class CollectionPostOperationSuccess extends CollectionState {
  final String message;

  const CollectionPostOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}
