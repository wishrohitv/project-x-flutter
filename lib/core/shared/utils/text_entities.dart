import 'package:flutter/widgets.dart' show StringCharacters;

/// Finds @mentions and #hashtags in post text.
///
/// A symbol only starts an entity at the start of the text or after a
/// character that can't be part of a word, so `john@gmail.com` is not a
/// mention. Usernames are ASCII (letters, digits, underscore). Hashtags may
/// use letters from any script, including combining vowel signs, so `#मीम`
/// is one tag.
class TextEntities {
  TextEntities._();

  static final RegExp pattern = RegExp(
    r'(?<![\p{L}\p{M}\p{N}_@#])(?:@([A-Za-z0-9_]+)|#([\p{L}\p{M}\p{N}_]+))',
    unicode: true,
  );

  /// Unique hashtags in [text], lowercased, without `#`.
  static List<String> hashtags(String text) {
    final tags = <String>{};
    for (final match in pattern.allMatches(text)) {
      final tag = match.group(2);
      if (tag != null) tags.add(tag.toLowerCase());
    }
    return tags.toList();
  }

  /// Unique mentioned usernames in [text], without `@`.
  static List<String> mentions(String text) {
    final names = <String>{};
    for (final match in pattern.allMatches(text)) {
      final name = match.group(1);
      if (name != null) names.add(name);
    }
    return names.toList();
  }

  /// Shortens [text] to at most [limit] code points without splitting an
  /// emoji, flag or other multi-part character, and without cutting a word
  /// in half when there's a space late enough. Always returns a prefix of
  /// [text].
  static String truncate(String text, int limit) {
    if (text.runes.length <= limit) return text;
    final buffer = StringBuffer();
    var used = 0;
    for (final character in text.characters) {
      final size = character.runes.length;
      if (used + size > limit) break;
      buffer.write(character);
      used += size;
    }
    var cut = buffer.toString();
    final lastSpace = cut.lastIndexOf(RegExp(r'\s'));
    if (lastSpace > cut.length * 0.6) cut = cut.substring(0, lastSpace);
    return cut.trimRight();
  }
}
