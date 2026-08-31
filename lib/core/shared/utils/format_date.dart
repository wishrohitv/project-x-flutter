import 'package:intl/intl.dart';

String formatDate(DateTime date) {
  final now = DateTime.now().toLocal();
  final localDate = date.toLocal();
  final difference = now.difference(localDate);

  if (now.year == localDate.year &&
      now.month == localDate.month &&
      now.day == localDate.day) {
    if (difference.inSeconds < 60) {
      return difference.inSeconds <= 1
          ? 'just now'
          : '${difference.inSeconds} seconds ago';
    }

    if (difference.inMinutes < 60) {
      return difference.inMinutes == 1
          ? '1 minute ago'
          : '${difference.inMinutes} minutes ago';
    }

    return difference.inHours == 1
        ? '1 hour ago'
        : '${difference.inHours} hours ago';
  }

  return DateFormat('dd-MM-yyyy HH:mm').format(localDate);
}
