/// Pure Dart date/time formatting helpers converting UTC timestamps to device local time.
abstract final class DateFormatter {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatDayHeader(DateTime utcDateTime, {DateTime? nowLocal}) {
    final local = utcDateTime.toLocal();
    final reference = (nowLocal ?? DateTime.now()).toLocal();
    final localDay = DateTime(local.year, local.month, local.day);
    final today = DateTime(reference.year, reference.month, reference.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (localDay == today) return 'Today';
    if (localDay == yesterday) return 'Yesterday';
    return '${_months[local.month - 1]} ${local.day}, ${local.year}';
  }

  static String formatTime24(DateTime utcDateTime) {
    final local = utcDateTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String formatFullDateTime(DateTime utcDateTime) {
    final local = utcDateTime.toLocal();
    final date = '${_months[local.month - 1]} ${local.day}, ${local.year}';
    return '$date • ${formatTime24(local)}';
  }
}
