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
