import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';

void main() {
  (String, String) cells(String value, int digits, int fraction) =>
      MeterDrum.cellsFor(
        Decimal.parse(value),
        digits: digits,
        fractionDigits: fraction,
      );

  test('pads whole digits with zeros and fills the red drums', () {
    expect(cells('142.371', 5, 3), ('00142', '371'));
    expect(cells('142.3', 5, 3), ('00142', '300'));
    expect(cells('18427', 5, 0), ('18427', ''));
  });

  test('shows every digit of a value larger than the drum', () {
    expect(cells('123456', 5, 0), ('123456', ''));
  });

  _drumWidgetTests();
}

Widget _drum(String value, {bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.light,
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Center(
      child: MeterDrum(
        value: Decimal.parse(value),
        digits: 3,
        fractionDigits: 0,
      ),
    ),
  ),
);

void _drumWidgetTests() {
  testWidgets('rolls a changed digit to its new place', (tester) async {
    await tester.pumpWidget(_drum('123'));
    expect(find.text('3'), findsOneWidget);

    await tester.pumpWidget(_drum('124'));
    await tester.pump(const Duration(milliseconds: 100));
    // Mid-roll both the old and the new digit are on the wheel.
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('jumps straight to the digit when animations are off', (
    tester,
  ) async {
    await tester.pumpWidget(_drum('123', reduceMotion: true));
    await tester.pumpWidget(_drum('124', reduceMotion: true));
    await tester.pump();
    expect(find.text('3'), findsNothing);
    expect(find.text('4'), findsOneWidget);
  });
}
