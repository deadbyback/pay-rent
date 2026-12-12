import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/night_banner.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';
import 'package:pay_rent/core/widgets/night/night_loader.dart';
import 'package:pay_rent/core/widgets/night/night_plate.dart';
import 'package:pay_rent/core/widgets/night/night_status_chip.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 360,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 800);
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

void main() {
  group('NightPlate', () {
    testWidgets('shows the amount and one segment per meter', (tester) async {
      await _pump(
        tester,
        const NightPlate(
          label: 'Декабрь 2026 · Черновик',
          amount: '19 279,16 ₴',
          details: 'Оплачено 15 000 ₴ из 19 280 ₴',
          progressCaption: 'Снято 3 из 4',
          segmentsDone: 3,
          segmentsTotal: 4,
        ),
      );
      expect(find.text('19 279,16 ₴'), findsOneWidget);
      expect(find.text('Снято 3 из 4'), findsOneWidget);
      expect(find.byKey(const ValueKey('segment-done')), findsNWidgets(3));
      expect(find.byKey(const ValueKey('segment-waiting')), findsOneWidget);
    });

    testWidgets('keeps a long amount on one line', (tester) async {
      await _pump(
        tester,
        const NightPlate(label: 'Январь', amount: '12 345 678,90 ₴'),
        width: 320,
      );
      final text = tester.widget<Text>(find.text('12 345 678,90 ₴'));
      expect(text.maxLines, 1);
      expect(text.softWrap, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('paints the role gradient', (tester) async {
      await _pump(tester, const NightPlate(label: 'Декабрь', amount: '100 ₴'));
      final box = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((d) => d.gradient != null);
      expect(box.gradient, NightTokens.zakat.plateGradient);
    });
  });

  group('NightButton', () {
    testWidgets('taps when enabled', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        NightButton(label: 'Снять показание', onPressed: () => taps++),
      );
      await tester.tap(find.text('Снять показание'));
      expect(taps, 1);
    });

    testWidgets('ignores taps when disabled or loading', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        Column(
          children: [
            const NightButton(label: 'Отключена', onPressed: null),
            NightButton(
              label: 'Грузится',
              onPressed: () => taps++,
              loading: true,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Отключена'), warnIfMissed: false);
      await tester.tap(find.text('Грузится'), warnIfMissed: false);
      expect(taps, 0);
      expect(find.byType(NightLoader), findsOneWidget);
    });

    testWidgets('is 52 high, or 44 when medium, with a 48 touch target', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          children: [
            NightButton(label: 'Большая', onPressed: () {}),
            NightButton(
              kind: NightButtonKind.secondary,
              label: 'Средняя',
              medium: true,
              onPressed: () {},
            ),
          ],
        ),
      );
      final large = tester.getSize(
        find
            .ancestor(
              of: find.text('Большая'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(large.height, 52);
      final medium = tester.getSize(
        find
            .ancestor(
              of: find.text('Средняя'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(medium.height, 44);
      final touch = tester.getSize(find.byType(NightButton).last);
      expect(touch.height, greaterThanOrEqualTo(48));
    });

    testWidgets('grows with the text scale instead of clipping', (
      tester,
    ) async {
      await _pump(
        tester,
        NightButton(label: 'Подтвердить показания', onPressed: () {}),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(NightButton)).height,
        greaterThanOrEqualTo(52),
      );
    });
  });

  group('NightStatusChip', () {
    testWidgets('has a word and an icon', (tester) async {
      await _pump(
        tester,
        const NightStatusChip(
          label: 'Оплачен 3 дек',
          status: NightStatus.plus,
          icon: Icons.check_circle,
        ),
      );
      expect(find.text('Оплачен 3 дек'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(
        tester.getSize(find.byType(NightStatusChip)).height,
        greaterThanOrEqualTo(24),
      );
    });

    testWidgets('colors the word by its status', (tester) async {
      await _pump(
        tester,
        const Column(
          children: [
            NightStatusChip(
              label: 'Срок завтра',
              status: NightStatus.due,
              icon: Icons.schedule,
            ),
            NightStatusChip(
              label: 'Просрочен 2 дня',
              status: NightStatus.danger,
              icon: Icons.error,
            ),
          ],
        ),
      );
      Color colorOf(String text) =>
          tester.widget<Text>(find.text(text)).style!.color!;
      expect(colorOf('Срок завтра'), NightTokens.zakat.due);
      expect(colorOf('Просрочен 2 дня'), NightTokens.zakat.danger);
    });
  });

  group('NightBanner', () {
    testWidgets('shows the sentence, an icon and an action', (tester) async {
      var pressed = false;
      await _pump(
        tester,
        NightBanner(
          kind: NightBannerKind.due,
          title: 'Расход выше обычного',
          message: 'Сверьте цифры с фото. Если они верные, сохраните.',
          actionLabel: 'Открыть фото',
          onAction: () => pressed = true,
        ),
      );
      expect(find.text('Расход выше обычного'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      await tester.tap(find.text('Открыть фото'));
      expect(pressed, isTrue);
      final action = tester.getSize(find.byType(TextButton));
      expect(action.height, greaterThanOrEqualTo(48));
    });

    testWidgets('is a live region for a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const NightBanner(
          kind: NightBannerKind.danger,
          message: 'Не удалось сохранить копию. Проверьте место на телефоне.',
        ),
      );
      expect(
        tester.getSemantics(find.byType(NightBanner)),
        matchesSemantics(
          isLiveRegion: true,
          label: 'Не удалось сохранить копию. Проверьте место на телефоне.',
        ),
      );
      handle.dispose();
    });
  });
}
