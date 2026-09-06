import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/collection_model.dart';
import '../../data/repository/collection_repository.dart';
import '../../../../core/shared/utils/app_errors.dart';

part 'collection_event.dart';
part 'collection_state.dart';

class CollectionBloc extends Bloc<CollectionEvent, CollectionState> {
  final CollectionRepository _collectionRepository;

  CollectionBloc({CollectionRepository? collectionRepository})
    : _collectionRepository = collectionRepository ?? CollectionRepository(),
      super(const CollectionInitial()) {
    on<CollectionFetchEvent>(_onCollectionFetch);
    on<CollectionCreateEvent>(_onCollectionCreate);
    on<CollectionUpdateEvent>(_onCollectionUpdate);
    on<CollectionDeleteEvent>(_onCollectionDelete);
    on<CollectionAddPostEvent>(_onCollectionAddPost);
    on<CollectionRemovePostEvent>(_onCollectionRemovePost);
  }

  Future<void> _onCollectionFetch(
    CollectionFetchEvent event,
    Emitter<CollectionState> emit,
  ) async {
    emit(const CollectionLoading());
    try {
      final collections = await _collectionRepository.getUserCollections(
        event.userId,
      );
      emit(CollectionLoaded(collections: collections));
    } catch (e) {
      emit(CollectionError(message: errorMessage(e)));
    }
  }

  Future<void> _onCollectionCreate(
    CollectionCreateEvent event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      final collection = await _collectionRepository.createCollection(
        name: event.name,
        description: event.description,
        userId: event.userId,
        isPublic: event.isPublic,
      );
      emit(CollectionCreated(collection: collection));

      // Re-fetch collections after creation
      add(CollectionFetchEvent(userId: event.userId));
    } catch (e) {
      emit(CollectionError(message: errorMessage(e)));
    }
  }

  Future<void> _onCollectionUpdate(
    CollectionUpdateEvent event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      final collection = await _collectionRepository.updateCollection(
        event.collectionId,
        name: event.name,
        description: event.description,
        isPublic: event.isPublic,
      );
      emit(CollectionUpdated(collection: collection));
    } catch (e) {
      emit(CollectionError(message: errorMessage(e)));
    }
  }

  Future<void> _onCollectionDelete(
    CollectionDeleteEvent event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await _collectionRepository.deleteCollection(event.collectionId);
      emit(CollectionDeleted(collectionId: event.collectionId));
    } catch (e) {
      emit(CollectionError(message: errorMessage(e)));
    }
  }

  Future<void> _onCollectionAddPost(
    CollectionAddPostEvent event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await _collectionRepository.addPostToCollection(
        event.collectionId,
        event.postId,
      );
      emit(
        const CollectionPostOperationSuccess(
          message: 'Post added to collection',
        ),
      );
    } catch (e) {
      emit(CollectionError(message: errorMessage(e)));
    }
  }

  Future<void> _onCollectionRemovePost(
    CollectionRemovePostEvent event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await _collectionRepository.removePostFromCollection(
        event.collectionId,
        event.postId,
      );
      emit(
        const CollectionPostOperationSuccess(
          message: 'Post removed from collection',
        ),
      );
    } catch (e) {
      emit(CollectionError(message: errorMessage(e)));
    }
  }
}
