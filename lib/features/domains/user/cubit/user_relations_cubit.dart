import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../data/user_repository.dart';

part 'user_relations_state.dart';

/// Follow and block state shared by every screen that shows a user.
class UserRelationsCubit extends Cubit<UserRelationsState> {
  UserRelationsCubit(this._repository, this._appUser)
    : super(const UserRelationsState());

  final UserRepository _repository;
  final AppUserCubit _appUser;
  final _errors = StreamController<String>.broadcast();
  final _messages = StreamController<String>.broadcast();

  Stream<String> get errors => _errors.stream;
  Stream<String> get messages => _messages.stream;

  UserRepository get repository => _repository;

  /// Records a fresh server value, for example after loading a profile.
  void seed(int userId, {required bool isFollowing}) {
    if (isClosed) return;
    emit(
      state.copyWith(
        following: {...state.following, userId: isFollowing},
        followerDelta: Map.of(state.followerDelta)..remove(userId),
      ),
    );
  }

  /// Marks users as blocked, for example from the blocked accounts list.
  void seedBlocked(Iterable<int> userIds) {
    if (isClosed) return;
    emit(state.copyWith(blocked: {...state.blocked, ...userIds}));
  }

  void clear() => emit(const UserRelationsState());

  /// Follows or unfollows. [currentlyFollowing] is what the screen shows.
  Future<void> toggleFollow(
    int userId, {
    required bool currentlyFollowing,
  }) async {
    if (state.pending.contains(userId)) return;
    final target = !currentlyFollowing;
    _apply(userId, target, delta: target ? 1 : -1, pending: true);
    try {
      final result = await _repository.setFollowing(userId, target);
      if (result != target) {
        _apply(userId, result, delta: target ? -1 : 1);
      } else {
        _appUser.updateUser(
          (user) => user.copyWith(
            followingCount: math.max(0, user.followingCount + (target ? 1 : -1)),
          ),
        );
      }
    } on ConflictError catch (error) {
      // 409 means the server already had the state we asked for, unless the
      // user tried to follow themselves.
      final text = error.error.toLowerCase();
      if (text.contains('himself') || text.contains('yourself')) {
        _apply(userId, currentlyFollowing, delta: target ? -1 : 1);
        _errors.add("You can't follow yourself");
      } else {
        _apply(userId, target, delta: 0);
      }
    } catch (error) {
      _apply(userId, currentlyFollowing, delta: target ? -1 : 1);
      _errors.add(errorMessage(error));
    } finally {
      _setPending(userId, false);
    }
  }

  /// Blocks a user. Returns true on success.
  Future<bool> block(int userId, {String? username}) async {
    try {
      await _repository.setBlocked(userId, true);
    } on ConflictError {
      // Already blocked.
    } catch (error) {
      _errors.add(errorMessage(error));
      return false;
    }
    emit(
      state.copyWith(
        blocked: {...state.blocked, userId},
        following: {...state.following, userId: false},
      ),
    );
    _messages.add(username == null ? 'User blocked' : 'Blocked @$username');
    return true;
  }

  /// Unblocks a user. Returns true on success.
  Future<bool> unblock(int userId, {String? username}) async {
    try {
      await _repository.setBlocked(userId, false);
    } on ConflictError {
      // Already unblocked.
    } catch (error) {
      _errors.add(errorMessage(error));
      return false;
    }
    emit(state.copyWith(blocked: Set.of(state.blocked)..remove(userId)));
    _messages.add(username == null ? 'User unblocked' : 'Unblocked @$username');
    return true;
  }

  /// Sends a report. Returns true on success.
  Future<bool> report(int userId, String reason) async {
    try {
      await _repository.reportUser(userId, reason);
      _messages.add("Thanks for reporting. We'll review this account.");
      return true;
    } catch (error) {
      _errors.add(errorMessage(error));
      return false;
    }
  }

  void _apply(int userId, bool value, {required int delta, bool? pending}) {
    if (isClosed) return;
    final deltas = Map<int, int>.of(state.followerDelta);
    deltas[userId] = (deltas[userId] ?? 0) + delta;
    final nextPending = Set<int>.of(state.pending);
    if (pending == true) nextPending.add(userId);
    emit(
      state.copyWith(
        following: {...state.following, userId: value},
        followerDelta: deltas,
        pending: nextPending,
      ),
    );
  }

  void _setPending(int userId, bool active) {
    if (isClosed) return;
    final next = Set<int>.of(state.pending);
    active ? next.add(userId) : next.remove(userId);
    emit(state.copyWith(pending: next));
  }

  @override
  Future<void> close() {
    _errors.close();
    _messages.close();
    return super.close();
  }
}
