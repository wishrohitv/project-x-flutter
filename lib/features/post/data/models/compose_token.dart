import 'package:equatable/equatable.dart';

enum ComposeTokenKind { mention, hashtag }

/// The @mention or #hashtag being typed at the cursor.
///
/// Uses the same word-start rule as `TextEntities.pattern`, so
/// `john@gmail.com` never triggers mention suggestions.
class ComposeToken extends Equatable {
  const ComposeToken({
    required this.kind,
    required this.query,
    required this.start,
    required this.end,
  });

  final ComposeTokenKind kind;

  /// What was typed after the symbol, up to the cursor.
  final String query;

  /// Index of the `@` or `#`.
  final int start;

  /// End of the word, which can be after the cursor.
  final int end;

  bool get isMention => kind == ComposeTokenKind.mention;

  static final _beforeCursor = RegExp(
    r'(?<![\p{L}\p{M}\p{N}_@#])([@#])([\p{L}\p{M}\p{N}_]*)$',
    unicode: true,
  );
  static final _afterCursor = RegExp(r'^[\p{L}\p{M}\p{N}_]*', unicode: true);
  static final _username = RegExp(r'^[A-Za-z0-9_]*$');

  /// The token around [cursor] in [text], or null when the cursor isn't in
  /// a mention or hashtag. Mentions need at least one character after `@`.
  static ComposeToken? at(String text, int cursor) {
    if (cursor <= 0 || cursor > text.length) return null;
    final match = _beforeCursor.firstMatch(text.substring(0, cursor));
    if (match == null) return null;
    final isMention = match.group(1) == '@';
    final typed = match.group(2) ?? '';
    if (isMention && (typed.isEmpty || !_username.hasMatch(typed))) {
      return null;
    }
    final rest = _afterCursor.firstMatch(text.substring(cursor))?.group(0);
    return ComposeToken(
      kind: isMention ? ComposeTokenKind.mention : ComposeTokenKind.hashtag,
      query: typed,
      start: match.start,
      end: cursor + (rest?.length ?? 0),
    );
  }

  /// Replaces the token in [text] with [replacement] (symbol included) and
  /// one space. Returns the new text and where the cursor goes.
  ({String text, int cursor}) applyTo(String text, String replacement) {
    final before = text.substring(0, start);
    var after = end <= text.length ? text.substring(end) : '';
    if (after.startsWith(' ')) after = after.substring(1);
    final inserted = '$replacement ';
    return (
      text: '$before$inserted$after',
      cursor: before.length + inserted.length,
    );
  }

  @override
  List<Object?> get props => [kind, query, start, end];
}
