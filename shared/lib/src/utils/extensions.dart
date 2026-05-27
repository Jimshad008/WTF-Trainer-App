import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String toChatTime() {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1 && now.day == day) {
      return DateFormat.jm().format(this);
    } else if (difference.inDays < 7) {
      return DateFormat('E, h:mm a').format(this);
    } else {
      return DateFormat('MMM d, y').format(this);
    }
  }

  String toScheduleFormat() {
    return DateFormat('MMM d, y • h:mm a').format(this);
  }
}

extension DurationExtensions on int {
  String toDurationString() {
    final minutes = this ~/ 60;
    final seconds = this % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
