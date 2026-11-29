/// A calendar month a statement covers, such as November 2026.
extension type const BillingPeriod._(int _index) {
  /// [month] is 1 for January to 12 for December.
  factory of(int year, int month) => BillingPeriod._(year * 12 + month - 1);

  /// The month that contains [day].
  factory containing(DateTime day) => BillingPeriod.of(day.year, day.month);

  /// Parses a `YYYY-MM` key; returns `null` for anything else.
  static BillingPeriod? tryParse(String key) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(key);
    if (match == null) return null;
    final month = int.parse(match[2]!);
    if (month < 1 || month > 12) return null;
    return BillingPeriod.of(int.parse(match[1]!), month);
  }

  int get year => _index ~/ 12;

  int get month => _index % 12 + 1;

  /// First day of the month (UTC midnight).
  DateTime get start => DateTime.utc(year, month);

  /// Last day of the month (UTC midnight).
  DateTime get end => DateTime.utc(year, month + 1, 0);

  bool includes(DateTime day) => !day.isBefore(start) && !day.isAfter(end);

  BillingPeriod get next => BillingPeriod._(_index + 1);

  BillingPeriod get previous => BillingPeriod._(_index - 1);

  bool isBefore(BillingPeriod other) => _index < other._index;

  bool isAfter(BillingPeriod other) => _index > other._index;

  /// `YYYY-MM`, used in the database and in routes.
  String get key => '$year-${month.toString().padLeft(2, '0')}';
}
