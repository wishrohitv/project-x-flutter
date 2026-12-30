import 'package:intl/intl.dart';

/// Short relative time used by the notification list ("5m", "3h", "2w").
String formatNotificationTime(DateTime? timestamp) {
  if (timestamp == null) return '';
  final now = DateTime.now();
  final difference = now.difference(timestamp);

  if (difference.inSeconds < 60) {
    return 'Just now';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes}m';
  } else if (difference.inHours < 24) {
    return '${difference.inHours}h';
  } else if (difference.inDays < 7) {
    return '${difference.inDays}d';
  } else {
    final weeks = (difference.inDays / 7).floor();
    return '${weeks}w';
  }
}

/// Time shown on post cards: relative for the last week, then a date.
String formatPostTime(DateTime timestamp, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final difference = current.difference(timestamp);
  if (difference.isNegative || difference.inSeconds < 60) return 'now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m';
  if (difference.inHours < 24) return '${difference.inHours}h';
  if (difference.inDays < 7) return '${difference.inDays}d';
  if (timestamp.year == current.year) {
    return DateFormat('d MMM').format(timestamp);
  }
  return DateFormat('d MMM yyyy').format(timestamp);
}

/// Full date and time, used on the post detail screen.
String formatFullDate(DateTime timestamp) =>
    DateFormat('h:mm a · d MMM yyyy').format(timestamp);

/// Compact counts: 999, 1.2K, 15K, 3.4M, 2B.
String formatCount(int value) {
  if (value < 0) return '-${formatCount(-value)}';
  if (value < 1000) return '$value';
  const units = ['K', 'M', 'B'];
  var scaled = value / 1000;
  for (var i = 0; i < units.length; i++) {
    // Round before choosing the unit, so 999,500 shows as 1M, not 1000K.
    final rounded = scaled < 10
        ? (scaled * 10).round() / 10
        : scaled.round().toDouble();
    if (rounded < 1000 || i == units.length - 1) {
      var text = rounded.toStringAsFixed(rounded < 10 ? 1 : 0);
      if (text.endsWith('.0')) text = text.substring(0, text.length - 2);
      return '$text${units[i]}';
    }
    scaled /= 1000;
  }
  return '$value';
}
