import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/model/user_summary.dart';
import '../../data/models/compose_token.dart';
import '../../data/repositories/compose_suggestions_repository.dart';

part 'compose_suggestions_state.dart';

/// Suggestions for the @mention or #hashtag at the composer's cursor.
///
/// User searches wait [debounce] after the last keystroke. Hashtags come
/// from the trending list, loaded once and filtered here.
class ComposeSuggestionsCubit extends Cubit<ComposeSuggestionsState> {
  ComposeSuggestionsCubit(this._repository)
    : super(const ComposeSuggestionsState());

  final ComposeSuggestionsRepository _repository;
  Timer? _timer;

  static const debounce = Duration(milliseconds: 400);
  static const maxResults = 6;

  /// Call whenever the text or the cursor changes. [token] is the entity at
  /// the cursor, or null.
  void update(ComposeToken? token) {
    if (token == state.token) return;
    _timer?.cancel();
    if (token == null) {
      if (state.token != null) emit(const ComposeSuggestionsState());
      return;
    }

    final sameKind = state.token?.kind == token.kind;
    emit(
      ComposeSuggestionsState(
        token: token,
        // Keep the previous results on screen while the next ones load.
        users: token.isMention && sameKind ? state.users : const [],
        hashtags: !token.isMention && sameKind ? state.hashtags : const [],
        isLoading: true,
      ),
    );
    // Cached results show right away; anything that needs a request waits
    // for typing to pause.
    if (token.isMention) {
      if (_repository.hasUsersFor(token.query)) {
        _loadUsers(token);
      } else {
        _timer = Timer(debounce, () => _loadUsers(token));
      }
    } else {
      if (_repository.hasTrending) {
        _loadHashtags(token);
      } else {
        _timer = Timer(debounce, () => _loadHashtags(token));
      }
    }
  }

  void clear() {
    _timer?.cancel();
    if (state.token != null) emit(const ComposeSuggestionsState());
  }

  Future<void> _loadUsers(ComposeToken token) async {
    List<UserSummary> users;
    try {
      users = await _repository.searchUsers(token.query);
    } catch (_) {
      users = const [];
    }
    if (isClosed || state.token != token) return;
    emit(
      ComposeSuggestionsState(
        token: token,
        users: users.take(maxResults).toList(),
      ),
    );
  }

  Future<void> _loadHashtags(ComposeToken token) async {
    List<String> words;
    try {
      words = await _repository.trendingHashtags();
    } catch (_) {
      words = const [];
    }
    if (isClosed || state.token != token) return;
    final query = token.query.toLowerCase();
    final prefixed = words.where((w) => w.toLowerCase().startsWith(query));
    final containing = words.where((w) {
      final lower = w.toLowerCase();
      return !lower.startsWith(query) && lower.contains(query);
    });
    emit(
      ComposeSuggestionsState(
        token: token,
        hashtags: [...prefixed, ...containing].take(maxResults).toList(),
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
