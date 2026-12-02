const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _shortWeekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatLongDate(DateTime date) {
  final weekday = _weekdayNames[date.weekday - 1];
  final month = _monthNames[date.month - 1];
  return '$weekday, ${date.day} $month';
}

String formatShortWeekday(DateTime date) =>
    _shortWeekdayNames[date.weekday - 1];

String formatTime(DateTime date) {
  final local = date.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = local.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

String formatDateRange(DateTime start, DateTime end) {
  final localStart = start.toLocal();
  final localEnd = end.toLocal();

  if (localStart.year == localEnd.year &&
      localStart.month == localEnd.month &&
      localStart.day == localEnd.day) {
    return formatLongDate(localStart);
  }

  if (localStart.year == localEnd.year && localStart.month == localEnd.month) {
    return '${localStart.day}–${localEnd.day} ${_monthNames[localStart.month - 1]}';
  }

  final startMonth = _monthNames[localStart.month - 1].substring(0, 3);
  final endMonth = _monthNames[localEnd.month - 1].substring(0, 3);
  return '${localStart.day} $startMonth – ${localEnd.day} $endMonth';
}
