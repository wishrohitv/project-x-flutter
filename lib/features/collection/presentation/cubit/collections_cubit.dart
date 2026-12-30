import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../data/models/collection_model.dart';
import '../../data/repositories/collection_repository.dart';

part 'collections_state.dart';

/// The signed-in user's collections, shared by the collections tab, the
/// collection screen and the "Save to collection" sheet. Provided app-wide.
///
/// It never loads by itself: screens call [load] when they are shown. It
/// clears on logout and when another account signs in. Outcomes of actions
/// are reported with [showAppSnackBar].
class CollectionsCubit extends Cubit<CollectionsState> {
  CollectionsCubit({required this.repository, required AppUserCubit appUser})
    : _appUser = appUser,
      _userId = appUser.user?.userId,
      super(const CollectionsState()) {
    _userSubscription = appUser.stream.listen(_onUserChanged);
  }

  /// Also used by the collection screen to load a collection's posts.
  final CollectionRepository repository;
  final AppUserCubit _appUser;
  late final StreamSubscription<AppUserState> _userSubscription;

  /// The user the current list belongs to.
  int? _userId;

  /// Bumped by [refresh] and [clear] so older responses are dropped.
  int _generation = 0;

  /// The loaded collection with [id], if any.
  CollectionModel? byId(int id) {
    for (final collection in state.items) {
      if (collection.id == id) return collection;
    }
    return null;
  }

  /// Loads the list unless it is loaded or loading. Retries after a failed
  /// load.
  Future<void> load() async {
    if (state.isLoading || (state.loaded && state.error == null)) return;
    await refresh();
  }

  Future<void> refresh() async {
    final userId = _appUser.user?.userId;
    if (userId == null) {
      clear();
      return;
    }
    final generation = ++_generation;
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final items = await repository.getCollections(userId);
      if (isClosed || generation != _generation) return;
      emit(CollectionsState(items: items, loaded: true));
    } catch (error) {
      if (isClosed || generation != _generation) return;
      final message = errorMessage(error);
      emit(state.copyWith(isLoading: false, loaded: true, error: message));
      // With nothing on screen the error view shows the message instead.
      if (state.items.isNotEmpty) showAppSnackBar(message, isError: true);
    }
  }

  /// Creates a collection. Returns it, or null when it failed.
  Future<CollectionModel?> create(String name, String description) async {
    final cleanName = name.trim();
    final cleanDescription = description.trim();
    if (!_isValid(cleanName, cleanDescription)) return null;
    try {
      final created = await repository.createCollection(
        name: cleanName,
        description: cleanDescription,
      );
      final CollectionModel? result;
      if (created != null) {
        if (!isClosed) {
          emit(
            state.copyWith(
              items: [
                created,
                ...state.items.where((item) => item.id != created.id),
              ],
            ),
          );
        }
        result = created;
      } else {
        // Older backends don't send the new collection back.
        await refresh();
        result = _newestNamed(cleanName);
      }
      showAppSnackBar('Collection created');
      return result;
    } catch (error) {
      showAppSnackBar(errorMessage(error), isError: true);
      return null;
    }
  }

  /// Saves a new name and description. Returns true on success.
  Future<bool> rename(int id, String name, String description) async {
    final cleanName = name.trim();
    final cleanDescription = description.trim();
    if (!_isValid(cleanName, cleanDescription)) return false;
    try {
      final updated = await repository.updateCollection(
        id,
        name: cleanName,
        description: cleanDescription,
      );
      // Keep the local post count: the update response may leave it out.
      _update(
        id,
        (item) => item.copyWith(
          name: updated?.name ?? cleanName,
          description: updated?.description ?? cleanDescription,
          updatedAt: updated?.updatedAt ?? DateTime.now(),
        ),
      );
      showAppSnackBar('Collection updated');
      return true;
    } catch (error) {
      showAppSnackBar(errorMessage(error), isError: true);
      return false;
    }
  }

  /// Deletes a collection (not its posts). Returns true on success.
  Future<bool> delete(int id) async {
    try {
      await repository.deleteCollection(id);
    } on ResourceNotFoundError {
      // Already gone.
    } catch (error) {
      showAppSnackBar(errorMessage(error), isError: true);
      return false;
    }
    if (!isClosed) {
      emit(
        state.copyWith(
          items: state.items.where((item) => item.id != id).toList(),
        ),
      );
    }
    showAppSnackBar('Collection deleted');
    return true;
  }

  /// Adds a post. Returns true when it was added.
  Future<bool> addPost(int collectionId, int postId) async {
    try {
      await repository.addPost(collectionId, postId);
    } on ConflictError {
      showAppSnackBar('Already in this collection');
      return false;
    } catch (error) {
      showAppSnackBar(errorMessage(error), isError: true);
      return false;
    }
    _update(
      collectionId,
      (item) => item.copyWith(postCount: item.postCount + 1),
    );
    final name = byId(collectionId)?.name;
    showAppSnackBar(name == null ? 'Saved to collection' : 'Saved to $name');
    return true;
  }

  /// Removes a post. Returns true on success.
  Future<bool> removePost(int collectionId, int postId) async {
    try {
      await repository.removePost(collectionId, postId);
    } catch (error) {
      showAppSnackBar(errorMessage(error), isError: true);
      return false;
    }
    _update(
      collectionId,
      (item) => item.copyWith(postCount: math.max(0, item.postCount - 1)),
    );
    showAppSnackBar('Removed from collection');
    return true;
  }

  /// Forgets the list, for example after logout.
  void clear() {
    _generation++;
    if (!isClosed) emit(const CollectionsState());
  }

  void _onUserChanged(AppUserState userState) {
    if (userState is AppUserCheckingState) return;
    final userId = userState is AppUserLoggedInState
        ? userState.userModel.userId
        : null;
    if (userId == _userId) return;
    _userId = userId;
    clear();
  }

  void _update(int id, CollectionModel Function(CollectionModel item) change) {
    if (isClosed || byId(id) == null) return;
    emit(
      state.copyWith(
        items: [
          for (final item in state.items) item.id == id ? change(item) : item,
        ],
      ),
    );
  }

  /// The most recent loaded collection called [name].
  CollectionModel? _newestNamed(String name) {
    CollectionModel? newest;
    for (final item in state.items) {
      if (item.name == name && (newest == null || item.id > newest.id)) {
        newest = item;
      }
    }
    return newest;
  }

  bool _isValid(String name, String description) {
    final String? problem;
    if (name.isEmpty) {
      problem = 'Give the collection a name';
    } else if (name.length > CollectionModel.maxNameLength) {
      problem =
          'Use ${CollectionModel.maxNameLength} characters or fewer for '
          'the name';
    } else if (description.length > CollectionModel.maxDescriptionLength) {
      problem =
          'Use ${CollectionModel.maxDescriptionLength} characters or fewer '
          'for the description';
    } else {
      problem = null;
    }
    if (problem != null) showAppSnackBar(problem, isError: true);
    return problem == null;
  }

  @override
  Future<void> close() {
    _userSubscription.cancel();
    return super.close();
  }
}
