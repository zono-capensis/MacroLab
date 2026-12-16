/// Strips time-of-day components to keep date comparisons purely local by day.
DateTime normalizeLocalDate(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

/// Formats a local [DateTime] as an ISO-8601 date string (`YYYY-MM-DD`)
/// without UTC conversion to prevent timezone drift across calendar days.
String formatIsoDate(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
