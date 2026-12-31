import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../../../core/shared/utils/text_entities.dart';
import '../data/post_repository.dart';

part 'post_store_state.dart';

/// One source of truth for post state across screens.
///
/// Lists keep their own [PostModel] snapshots; widgets show
/// `state.resolve(snapshot)`, so a like on the feed also shows on the post
/// screen and the profile. Actions update optimistically and roll back on
/// failure. Failures are reported on [errors] and [messages].
class PostStoreCubit extends Cubit<PostStoreState> {
  PostStoreCubit(this._repository) : super(const PostStoreState());

  final PostRepository _repository;
  final _errors = StreamController<String>.broadcast();
  final _messages = StreamController<String>.broadcast();
  final Set<int> _loading = {};

  /// Error messages to show to the user.
  Stream<String> get errors => _errors.stream;

  /// Confirmation messages to show to the user.
  Stream<String> get messages => _messages.stream;

  PostRepository get repository => _repository;

  /// Stores fresh copies from the server.
  void upsertAll(Iterable<PostModel> posts) {
    if (posts.isEmpty || isClosed) return;
    final next = Map<int, PostModel>.of(state.posts);
    for (final post in posts) {
      next[post.postId] = post;
    }
    emit(state.copyWith(posts: next));
  }

  void upsert(PostModel post) => upsertAll([post]);

  /// Forgets everything, for example after logout.
  void clear() {
    _loading.clear();
    emit(const PostStoreState());
  }

  /// Loads a post that isn't in the store yet (used for quoted posts).
  Future<void> ensureLoaded(int postId) async {
    if (state.posts.containsKey(postId) ||
        state.unavailable.contains(postId) ||
        _loading.contains(postId)) {
      return;
    }
    _loading.add(postId);
    try {
      upsert(await _repository.getPost(postId));
    } on ResourceNotFoundError {
      _markUnavailable(postId);
    } on ForbiddenError {
      _markUnavailable(postId);
    } catch (_) {
      // Transient failure: a later rebuild may try again.
    } finally {
      _loading.remove(postId);
    }
  }

  Future<void> toggleLike(PostModel post) => _toggle(
    snapshot: post,
    action: 'like',
    read: (p) => p.isLiked,
    count: (p) => p.likeCount,
    write: (p, value, count) => p.copyWith(isLiked: value, likeCount: count),
    send: _repository.setLiked,
  );

  Future<void> toggleBookmark(PostModel post) => _toggle(
    snapshot: post,
    action: 'bookmark',
    read: (p) => p.isBookmarked,
    count: (p) => p.bookmarkCount,
    write: (p, value, count) =>
        p.copyWith(isBookmarked: value, bookmarkCount: count),
    send: _repository.setBookmarked,
    successMessage: (value) =>
        value ? 'Added to bookmarks' : 'Removed from bookmarks',
  );

  Future<void> toggleRepost(PostModel post) => _toggle(
    snapshot: post,
    action: 'repost',
    read: (p) => p.isReposted,
    count: (p) => p.repostCount,
    write: (p, value, count) =>
        p.copyWith(isReposted: value, repostCount: count),
    send: _repository.setReposted,
    successMessage: (value) => value ? 'Reposted' : 'Repost removed',
  );

  /// Marks or unmarks one of your own posts as a meme template.
  Future<void> toggleTemplate(PostModel post) async {
    final key = '${post.postId}:template';
    if (state.pending.contains(key)) return;
    final before = state.resolve(post);
    _setPending(key, true);
    try {
      final value = await _repository.setTemplate(
        before.postId,
        !before.isTemplate,
      );
      upsert(state.resolve(before).copyWith(isTemplate: value));
      _messages.add(value ? 'Marked as a template' : 'No longer a template');
    } catch (error) {
      _errors.add(errorMessage(error));
    } finally {
      _setPending(key, false);
    }
  }

  /// Deletes one of your own posts. Returns true on success.
  Future<bool> deletePost(PostModel post) async {
    try {
      await _repository.deletePost(post.postId);
      emit(state.copyWith(deleted: {...state.deleted, post.postId}));
      _messages.add('Post deleted');
      return true;
    } catch (error) {
      _errors.add(errorMessage(error));
      return false;
    }
  }

  /// Saves an edit. Returns true on success.
  Future<bool> updatePost(
    PostModel post, {
    required String text,
    required bool isPublic,
    required bool isNsfw,
  }) async {
    try {
      await _repository.updatePost(
        post.postId,
        text: text,
        isPublic: isPublic,
        isNsfw: isNsfw,
      );
      final current = state.resolve(post);
      upsert(
        current.copyWith(
          text: text.trim().isEmpty ? current.text : text.trim(),
          tags: TextEntities.hashtags(text),
          isPublic: isPublic,
          ageRating: isNsfw ? 'NSFW' : 'pg13',
        ),
      );
      _messages.add('Post updated');
      return true;
    } catch (error) {
      _errors.add(errorMessage(error));
      return false;
    }
  }

  /// Sends a report. Returns true on success.
  Future<bool> reportPost(PostModel post, String reason) async {
    try {
      await _repository.reportPost(post.postId, reason);
      _messages.add("Thanks for reporting. We'll review this post.");
      return true;
    } catch (error) {
      _errors.add(errorMessage(error));
      return false;
    }
  }

  /// Call after a new post or quote is published. Feeds listen to
  /// [PostStoreState.createdCount] and reload.
  void postCreated() {
    if (isClosed) return;
    emit(state.copyWith(createdCount: state.createdCount + 1));
  }

  /// Call after a quote of [post] is published.
  void quoteAdded(PostModel post) {
    final current = state.resolve(post);
    upsert(current.copyWith(quoteCount: current.quoteCount + 1));
  }

  /// Call after a reply to [post] is published.
  void replyAdded(PostModel post) {
    final current = state.resolve(post);
    upsert(current.copyWith(repliesCount: current.repliesCount + 1));
  }

  Future<void> _toggle({
    required PostModel snapshot,
    required String action,
    required bool Function(PostModel post) read,
    required int Function(PostModel post) count,
    required PostModel Function(PostModel post, bool value, int count) write,
    required Future<bool> Function(int postId, bool value) send,
    String Function(bool value)? successMessage,
  }) async {
    final key = '${snapshot.postId}:$action';
    if (state.pending.contains(key)) return;

    final before = state.resolve(snapshot);
    final beforeValue = read(before);
    final beforeCount = count(before);
    final target = !beforeValue;

    _setPending(key, true);
    upsert(write(before, target, _countFor(beforeCount, beforeValue, target)));
    try {
      final result = await send(before.postId, target);
      upsert(
        write(
          state.resolve(before),
          result,
          _countFor(beforeCount, beforeValue, result),
        ),
      );
      if (successMessage != null) _messages.add(successMessage(result));
    } catch (error) {
      upsert(write(state.resolve(before), beforeValue, beforeCount));
      _errors.add(errorMessage(error));
    } finally {
      _setPending(key, false);
    }
  }

  static int _countFor(int baseCount, bool baseValue, bool newValue) {
    if (baseValue == newValue) return baseCount;
    return newValue ? baseCount + 1 : math.max(0, baseCount - 1);
  }

  void _setPending(String key, bool active) {
    if (isClosed) return;
    final next = Set<String>.of(state.pending);
    active ? next.add(key) : next.remove(key);
    emit(state.copyWith(pending: next));
  }

  void _markUnavailable(int postId) {
    if (isClosed) return;
    emit(state.copyWith(unavailable: {...state.unavailable, postId}));
  }

  @override
  Future<void> close() {
    _errors.close();
    _messages.close();
    return super.close();
  }
}
