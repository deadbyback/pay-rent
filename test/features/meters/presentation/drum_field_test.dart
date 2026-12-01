import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/features/meters/presentation/widgets/drum_field.dart';

void main() {
  late TextEditingController controller;

  setUp(() => controller = TextEditingController());
  tearDown(() => controller.dispose());

  Future<void> pump(
    WidgetTester tester, {
    String? ghost,
    bool screenReader = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(accessibleNavigation: screenReader),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: DrumField(
                fieldKey: const Key('drum'),
                controller: controller,
                digits: 5,
                fractionDigits: 3,
                label: 'Reading',
                unit: 'm³',
                ghost: ghost == null ? null : Decimal.parse(ghost),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder cell(int index) => find.byKey(ValueKey('drum.cell.$index'));

  /// Types one key the way a keyboard does: appends it to the text.
  Future<void> press(WidgetTester tester, String key) async {
    tester.testTextInput.updateEditingValue(
      TextEditingValue(text: controller.text + key),
    );
    await tester.pumpAndSettle();
  }

  Future<void> backspace(WidgetTester tester) async {
    final text = controller.text;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(text: text.substring(0, text.length - 1)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('typing fills cells from the selected one onwards', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(cell(2));
    await tester.pumpAndSettle();

    await press(tester, '1');
    await press(tester, '4');
    await press(tester, '2');
    expect(controller.text, '142.000');

    // A point jumps to the red cells.
    await press(tester, ',');
    await press(tester, '3');
    expect(controller.text, '142.300');
  });

  testWidgets('the first edit starts from the dimmed previous reading', (
    tester,
  ) async {
    await pump(tester, ghost: '142.371');
    expect(controller.text, isEmpty);

    await tester.tap(cell(4));
    await tester.pumpAndSettle();
    await press(tester, '7');
    expect(controller.text, '147.371');
  });

  testWidgets('backspace clears the cell before the cursor', (tester) async {
    await pump(tester);
    await tester.tap(cell(3));
    await tester.pumpAndSettle();
    await press(tester, '5');
    await press(tester, '6');
    expect(controller.text, '56.000');

    await backspace(tester);
    expect(controller.text, '50.000');
    await press(tester, '9');
    expect(controller.text, '59.000');
  });

  testWidgets('swiping a cell rolls its digit', (tester) async {
    await pump(tester, ghost: '142.371');
    await tester.drag(cell(4), const Offset(0, -45));
    await tester.pumpAndSettle();
    expect(controller.text, '143.371');

    await tester.drag(cell(4), const Offset(0, 65));
    await tester.pumpAndSettle();
    expect(controller.text, '141.371');
  });

  testWidgets('a pasted value replaces the reading', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('drum')), '104,2');
    await tester.pumpAndSettle();
    expect(controller.text, '104,2');
  });

  testWidgets('a recognized whole part puts the cursor on the red cells', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(cell(0));
    await tester.pumpAndSettle();
    controller.text = '1124.';
    await tester.pumpAndSettle();

    await press(tester, '4');
    expect(controller.text, '1124.400');
  });

  testWidgets('is a plain text field for screen readers', (tester) async {
    await pump(tester, screenReader: true);
    expect(cell(0), findsNothing);
    await tester.enterText(find.byKey(const Key('drum')), '15');
    expect(controller.text, '15');
  });
}
