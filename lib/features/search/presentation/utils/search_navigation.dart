import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';

final _leadingHashes = RegExp(r'^#+');
final _whitespace = RegExp(r'\s');

/// The tag (without `#`) when [query] is a single hashtag such as `#memes`,
/// otherwise null.
String? hashtagFromQuery(String query) {
  final text = query.trim();
  if (!text.startsWith('#') || text.contains(_whitespace)) return null;
  final tag = text.replaceFirst(_leadingHashes, '');
  return tag.isEmpty ? null : tag;
}

/// Opens what the user searched for: the hashtag feed for `#tag` (works for
/// guests), otherwise the search results (needs a login).
///
/// With [replace], the current route is replaced instead of covered, which
/// the results screen uses for a new search.
void submitSearch(BuildContext context, String query, {bool replace = false}) {
  final text = query.trim();
  if (text.isEmpty) return;
  final tag = hashtagFromQuery(text);
  final String location;
  if (tag != null) {
    location = Routes.hashtag(tag);
  } else {
    if (!ensureLoggedIn(
      context,
      message: 'Log in to search posts and people.',
    )) {
      return;
    }
    location = Routes.searchResults(text);
  }
  if (replace) {
    context.pushReplacement(location);
  } else {
    context.push(location);
  }
}
