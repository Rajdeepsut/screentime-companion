/// Formats a positive usage duration for compact display.
///
/// One minute is subtracted for non-zero values below one minute so the UI can
/// say "<1m" rather than rounding a ten-second visit up to a full minute.
String formatUsageDuration(int milliseconds) {
  if (milliseconds <= 0) return '0m';

  final totalMinutes = milliseconds ~/ Duration.millisecondsPerMinute;
  if (totalMinutes == 0) return '<1m';

  return _formatMinutes(totalMinutes);
}

/// Formats a total or average. Small non-zero averages are shown as "0m"
/// because "<1m" would be misleading inside a summary stat.
String formatTotalDuration(int milliseconds) {
  if (milliseconds <= 0) return '0m';
  final totalMinutes = milliseconds ~/ Duration.millisecondsPerMinute;
  return _formatMinutes(totalMinutes);
}

/// A short version for labels inside bars, for example "1h 20m" or "42m".
String formatCompactDuration(int milliseconds) {
  if (milliseconds <= 0) return '0m';
  final totalMinutes = milliseconds ~/ Duration.millisecondsPerMinute;
  if (totalMinutes < 1) return '<1m';
  if (totalMinutes < 60) return '${totalMinutes}m';

  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}

String _formatMinutes(int totalMinutes) {
  if (totalMinutes < 60) return '${totalMinutes}m';

  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}
