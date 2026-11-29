/// Calendar dates (installation day, scheme change day) are stored as UTC
/// midnight, so the same day is shown in every time zone.
extension CalendarDate on DateTime {
  /// This moment's day in the local calendar, as UTC midnight.
  DateTime toCalendarDate() {
    final local = toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  /// The same calendar day as a local date, for date pickers.
  DateTime toLocalCalendarDate() => DateTime(year, month, day);
}
