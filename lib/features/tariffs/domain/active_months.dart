/// The months of the year a charge applies in (FR-17), as a 12-bit mask:
/// bit 0 is January.
extension type const ActiveMonths(int mask) {
  factory of(Iterable<int> months) =>
      ActiveMonths(months.fold(0, (mask, month) => mask | (1 << (month - 1))));

  static const all = ActiveMonths(0xFFF);

  /// October to April, the usual heating season in Ukraine.
  static final heatingSeason = ActiveMonths.of(const [10, 11, 12, 1, 2, 3, 4]);

  /// [month] is 1 for January to 12 for December.
  bool contains(int month) => mask & (1 << (month - 1)) != 0;

  ActiveMonths toggle(int month) => ActiveMonths(mask ^ (1 << (month - 1)));

  bool get isAllYear => mask & 0xFFF == 0xFFF;

  bool get isEmpty => mask & 0xFFF == 0;

  List<int> get months => [
    for (var m = 1; m <= 12; m++)
      if (contains(m)) m,
  ];

  /// Runs of consecutive months, wrapping around the new year, for example
  /// `[(10, 4)]` for October to April. Empty for all year or no months.
  List<(int, int)> get ranges {
    if (isAllYear || isEmpty) return const [];
    // Start right after an inactive month so a wrapping run stays whole.
    final start = [for (var m = 1; m <= 12; m++) m]
        .firstWhere((m) => !contains(m == 1 ? 12 : m - 1) && contains(m));
    final result = <(int, int)>[];
    int? first;
    for (var i = 0; i < 12; i++) {
      final month = (start - 1 + i) % 12 + 1;
      final next = month % 12 + 1;
      if (contains(month)) {
        first ??= month;
        if (!contains(next) || i == 11) {
          result.add((first, month));
          first = null;
        }
      }
    }
    return result;
  }
}
