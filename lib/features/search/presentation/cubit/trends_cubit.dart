import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/utils/app_errors.dart';
import '../../data/models/trending_hashtag.dart';
import '../../data/repositories/search_repository.dart';

part 'trends_state.dart';

/// Trending people and hashtags for the side panel on wide windows.
///
/// - [load] asks the server only for lists that are missing, failed or older
///   than [maxAge], so the panel can call it every time it appears (the
///   trending routes allow 12 requests a minute).
/// - People are reloaded when the signed-in user changes: the list leaves out
///   the viewer and blocked accounts, and carries the viewer's follow state.
/// - Responses for older requests are dropped.
class TrendsCubit extends Cubit<TrendsState> {
  TrendsCubit({
    required this._repository,
    required AppUserCubit appUser,
    this.maxAge = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _userId = appUser.user?.userId,
       super(const TrendsState()) {
    _appUserSubscription = appUser.stream.listen(_onAppUserChanged);
  }

  /// How many people the panel shows.
  static const peopleCount = 5;

  final SearchRepository _repository;
  final DateTime Function() _clock;
  final Duration maxAge;
  late final StreamSubscription<AppUserState> _appUserSubscription;
  int? _userId;
  int _peopleRequest = 0;
  int _hashtagsRequest = 0;

  /// Loads whatever is missing or stale.
  Future<void> load() => Future.wait([_loadPeople(), _loadHashtags()]);

  Future<void> retryPeople() => _loadPeople(force: true);

  Future<void> retryHashtags() => _loadHashtags(force: true);

  void _onAppUserChanged(AppUserState appUser) {
    if (appUser is AppUserCheckingState) return;
    final userId = appUser is AppUserLoggedInState
        ? appUser.userModel.userId
        : null;
    if (userId == _userId) return;
    _userId = userId;
    // Nothing to redo if the panel hasn't asked yet.
    if (state.people.status != TrendsStatus.initial) {
      _loadPeople(force: true);
    }
  }

  bool _isFresh<T>(TrendsSection<T> section) {
    final loadedAt = section.loadedAt;
    return section.status == TrendsStatus.success &&
        loadedAt != null &&
        _clock().difference(loadedAt) < maxAge;
  }

  Future<void> _loadPeople({bool force = false}) async {
    final section = state.people;
    if (!force && (section.isLoading || _isFresh(section))) return;
    final request = ++_peopleRequest;
    emit(state.copyWith(people: section.loading()));
    try {
      final people = await _repository.trendingPeople(limit: peopleCount);
      if (isClosed || request != _peopleRequest) return;
      emit(
        state.copyWith(
          people: TrendsSection(
            status: TrendsStatus.success,
            items: people,
            loadedAt: _clock(),
          ),
        ),
      );
    } catch (error) {
      if (isClosed || request != _peopleRequest) return;
      emit(state.copyWith(people: state.people.failed(errorMessage(error))));
    }
  }

  Future<void> _loadHashtags({bool force = false}) async {
    final section = state.hashtags;
    if (!force && (section.isLoading || _isFresh(section))) return;
    final request = ++_hashtagsRequest;
    emit(state.copyWith(hashtags: section.loading()));
    try {
      final hashtags = await _repository.trending();
      if (isClosed || request != _hashtagsRequest) return;
      emit(
        state.copyWith(
          hashtags: TrendsSection(
            status: TrendsStatus.success,
            items: hashtags,
            loadedAt: _clock(),
          ),
        ),
      );
    } catch (error) {
      if (isClosed || request != _hashtagsRequest) return;
      emit(
        state.copyWith(hashtags: state.hashtags.failed(errorMessage(error))),
      );
    }
  }

  @override
  Future<void> close() {
    _appUserSubscription.cancel();
    return super.close();
  }
}
