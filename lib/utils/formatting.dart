import '../models/passbook_entry.dart';

/// "45s" or "3m 07s".
String formatDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % 60;
  if (minutes == 0) return '${seconds}s';
  return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
}

/// Marks rendered with decimals only when negative marking produced them.
String formatScore(double score) {
  return score == score.roundToDouble()
      ? score.round().toString()
      : score.toStringAsFixed(2);
}

/// "Today", "Yesterday", or "12 Mar".
String formatDay(DateTime when) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(when.year, when.month, when.day);
  final difference = today.difference(day).inDays;

  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';

  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${when.day} ${months[when.month - 1]}';
}

/// "Today, 14:05".
String formatTimestamp(DateTime when) {
  final hour = when.hour.toString().padLeft(2, '0');
  final minute = when.minute.toString().padLeft(2, '0');
  return '${formatDay(when)}, $hour:$minute';
}

/// Short label such as "Drill - Percentages".
String describeEntry(PassbookEntry entry) =>
    '${entry.mode.label} - ${entry.title}';
