import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/night_field.dart';
import 'package:pay_rent/core/widgets/night/night_option_row.dart';
import 'package:pay_rent/core/widgets/night/night_segmented.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.night(NightTokens.zakat),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
}

BoxDecoration _boxAround(WidgetTester tester, Finder inner) {
  return tester
      .widgetList<DecoratedBox>(
        find.ancestor(of: inner, matching: find.byType(DecoratedBox)),
      )
      .map((box) => box.decoration)
      .whereType<BoxDecoration>()
      .firstWhere((d) => d.border != null);
}

void main() {
  group('NightField', () {
    testWidgets('shows the label, the unit and takes input', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await _pump(
        tester,
        NightField(
          label: 'Показание',
          unit: 'м³',
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9,.]')),
          ],
        ),
      );
      expect(find.text('Показание'), findsOneWidget);
      expect(find.text('м³'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '142,371');
      expect(controller.text, '142,371');
    });

    testWidgets('the border follows focus and error', (tester) async {
      await _pump(
        tester,
        const Column(
          children: [
            NightField(label: 'Один'),
            SizedBox(height: 16),
            NightField(
              label: 'Два',
              errorText: 'Меньше прошлого (142,371). Проверьте цифры.',
            ),
          ],
        ),
      );
      const night = NightTokens.zakat;
      var first = _boxAround(tester, find.widgetWithText(TextField, '').first);
      expect(first.border!.top.color, night.borderStrong);
      expect(first.border!.top.width, 1);

      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      first = _boxAround(tester, find.byType(TextField).first);
      expect(first.border!.top.color, night.plateFrom);
      expect(first.border!.top.width, 2);

      final second = _boxAround(tester, find.byType(TextField).last);
      expect(second.border!.top.color, night.danger);
      expect(second.border!.top.width, 2);
      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
      expect(
        find.text('Меньше прошлого (142,371). Проверьте цифры.'),
        findsOneWidget,
      );
    });

    testWidgets('a disabled field keeps its reason and ignores input', (
      tester,
    ) async {
      await _pump(
        tester,
        const NightField(
          label: 'Лицевой счёт',
          enabled: false,
          helperText: 'Определится по адресу',
        ),
      );
      expect(find.text('Определится по адресу'), findsOneWidget);
      final box = _boxAround(tester, find.byType(TextField));
      expect(box.border!.top.color, NightTokens.zakat.line);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });

    testWidgets('is at least 52 high', (tester) async {
      await _pump(tester, const NightField(label: 'Название'));
      final box = find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(ConstrainedBox),
      );
      final heights = tester
          .widgetList(box)
          .map((w) => tester.getSize(find.byWidget(w)).height);
      expect(heights.any((h) => h >= 52), isTrue);
    });
  });

  group('NightOptionRow', () {
    testWidgets('marks the selected row by border and dot', (tester) async {
      var chosen = 'ru';
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              NightOptionRow(
                title: 'Русский',
                selected: chosen == 'ru',
                position: 1,
                count: 2,
                onTap: () => setState(() => chosen = 'ru'),
              ),
              const SizedBox(height: 8),
              NightOptionRow(
                title: 'Українська',
                subtitle: 'Ukrainian',
                selected: chosen == 'uk',
                position: 2,
                count: 2,
                onTap: () => setState(() => chosen = 'uk'),
              ),
            ],
          ),
        ),
      );
      const night = NightTokens.zakat;
      var ru = _boxAround(tester, find.text('Русский'));
      expect(ru.border!.top.color, night.plateFrom);
      expect(ru.border!.top.width, 2);

      await tester.tap(find.text('Українська'));
      await tester.pump();
      expect(chosen, 'uk');
      ru = _boxAround(tester, find.text('Русский'));
      expect(ru.border!.top.color, night.line);
      final uk = _boxAround(tester, find.text('Українська'));
      expect(uk.border!.top.width, 2);
    });

    testWidgets('reads as a radio with its position', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        NightOptionRow(
          title: 'Русский',
          selected: true,
          position: 1,
          count: 4,
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.byType(NightOptionRow)),
        matchesSemantics(
          label: 'Русский, 1 / 4',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isChecked: true,
          hasCheckedState: true,
          isSelected: true,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('is at least 56 high', (tester) async {
      await _pump(
        tester,
        NightOptionRow(title: 'Польша', selected: false, onTap: () {}),
      );
      expect(
        tester.getSize(find.byType(NightOptionRow)).height,
        greaterThanOrEqualTo(56),
      );
    });
  });

  group('NightSegmented', () {
    testWidgets('one selected, tap changes it', (tester) async {
      var value = 'bot';
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => NightSegmented<String>(
            selected: value,
            onChanged: (v) => setState(() => value = v),
            segments: const [
              NightSegment(value: 'bot', label: 'Бот'),
              NightSegment(value: 'site', label: 'Сайт'),
              NightSegment(value: 'phone', label: 'Телефон'),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Сайт'));
      await tester.pump();
      expect(value, 'site');
      final selected = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.color == NightTokens.zakat.plateFrom);
      expect(selected, hasLength(1));
      expect(selected.single.gradient, isNull);
    });

    testWidgets('four Ukrainian labels fit at the 2.0 text scale', (
      tester,
    ) async {
      await _pump(
        tester,
        NightSegmented<int>(
          selected: 0,
          onChanged: (_) {},
          segments: const [
            NightSegment(value: 0, label: 'Telegram'),
            NightSegment(value: 1, label: 'Viber'),
            NightSegment(value: 2, label: 'Пошта'),
            NightSegment(value: 3, label: 'Файл'),
          ],
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(NightSegmented<int>)).height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
