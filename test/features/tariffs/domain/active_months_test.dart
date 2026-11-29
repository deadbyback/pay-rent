import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';

void main() {
  group('ActiveMonths', () {
    test('all covers every month', () {
      expect(ActiveMonths.all.isAllYear, isTrue);
      expect(ActiveMonths.all.months, List.generate(12, (i) => i + 1));
      expect(ActiveMonths.all.ranges, isEmpty);
    });

    test('heating season runs October to April', () {
      final season = ActiveMonths.heatingSeason;
      expect(season.months, [1, 2, 3, 4, 10, 11, 12]);
      expect(season.contains(5), isFalse);
      expect(season.ranges, [(10, 4)]);
    });

    test('toggle adds and removes a month', () {
      final months = ActiveMonths.of(const [6]).toggle(7).toggle(6);
      expect(months.months, [7]);
      expect(months.toggle(7).isEmpty, isTrue);
    });

    test('ranges split runs and keep single months', () {
      expect(ActiveMonths.of(const [1, 2, 5, 9, 10, 12]).ranges, [
        (5, 5),
        (9, 10),
        (12, 2),
      ]);
      expect(ActiveMonths.of(const [3, 4, 5]).ranges, [(3, 5)]);
    });

    test('every month but one wraps around it', () {
      final months = ActiveMonths.all.toggle(6);
      expect(months.isAllYear, isFalse);
      expect(months.ranges, [(7, 5)]);
    });
  });
}
