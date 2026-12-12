import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';
import 'package:pay_rent/core/widgets/night/night_dialog.dart';
import 'package:pay_rent/core/widgets/night/night_loader.dart';
import 'package:pay_rent/core/widgets/night/night_nav_bar.dart';
import 'package:pay_rent/core/widgets/night/night_sheet.dart';
import 'package:pay_rent/core/widgets/night/night_state_screen.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
  bool disableAnimations = false,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.night(NightTokens.zakat),
      home: MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  group('NightLoader', () {
    testWidgets('turns and is a labelled live region', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Center(child: NightLoader(semanticLabel: 'Загрузка')),
      );
      expect(find.bySemanticsLabel('Загрузка'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('with no animations it stays still and fades', (tester) async {
      await _pump(
        tester,
        const Center(child: NightLoader(semanticLabel: 'Загрузка')),
        disableAnimations: true,
      );
      double opacity() => tester.widget<Opacity>(find.byType(Opacity)).opacity;
      final first = opacity();
      await tester.pump(const Duration(milliseconds: 500));
      expect(opacity(), lessThan(first));
      expect(opacity(), greaterThanOrEqualTo(0.4));
    });

    testWidgets('takes only the three sizes', (tester) async {
      expect(
        () => NightLoader(semanticLabel: 'x', size: 30),
        throwsAssertionError,
      );
    });
  });

  group('NightSheet', () {
    testWidgets('has the title, the main button and cancel', (tester) async {
      var saved = 0;
      await _pump(
        tester,
        Builder(
          builder: (context) => Center(
            child: NightButton(
              label: 'Открыть',
              onPressed: () => showNightSheet<void>(
                context: context,
                builder: (_) => NightSheet(
                  title: 'Отметить передачу',
                  primaryLabel: 'Сохранить',
                  onPrimary: () => saved++,
                  cancelLabel: 'Отмена',
                  child: const Text('Как передали'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      expect(find.text('Отметить передачу'), findsOneWidget);
      await tester.tap(find.text('Сохранить'));
      expect(saved, 1);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(find.text('Отметить передачу'), findsNothing);
    });
  });

  group('NightDialog', () {
    testWidgets('lists consequences and returns the choice', (tester) async {
      bool? result;
      await _pump(
        tester,
        Builder(
          builder: (context) => Center(
            child: NightButton(
              label: 'Спросить',
              onPressed: () async {
                result = await showNightDialog<bool>(
                  context: context,
                  builder: (_) => const NightDialog(
                    title: 'Сменить регион на Polska?',
                    consequences: [
                      NightConsequence('Показания и фото остаются'),
                      NightConsequence(
                        'Справочники Украины скроются',
                        warning: true,
                      ),
                    ],
                    primaryLabel: 'Сменить регион',
                    secondaryLabel: 'Оставить Украину',
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Спросить'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      await tester.tap(find.text('Оставить Украину'));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('Спросить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сменить регион'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });

  group('NightStateScreen', () {
    testWidgets('always offers a way forward', (tester) async {
      var manual = 0;
      await _pump(
        tester,
        NightStateScreen(
          icon: Icons.photo_camera_outlined,
          title: 'Нужен доступ к камере',
          body:
              'Камера нужна, чтобы прочитать цифры. Фото остаются на телефоне.',
          hint: 'Настройки → Приложения → Разрешения',
          primaryLabel: 'Открыть настройки',
          onPrimary: () {},
          secondaryLabel: 'Ввести вручную',
          onSecondary: () => manual++,
        ),
      );
      expect(find.text('Нужен доступ к камере'), findsOneWidget);
      await tester.tap(find.text('Ввести вручную'));
      expect(manual, 1);
      final icon = tester.widget<Icon>(
        find.byIcon(Icons.photo_camera_outlined),
      );
      expect(icon.color, NightTokens.zakat.plateFrom);
    });

    testWidgets('scrolls at a large font instead of overflowing', (
      tester,
    ) async {
      await _pump(
        tester,
        NightStateScreen(
          icon: Icons.speed,
          title: 'Добавьте первый счётчик',
          body: 'Счётчик нужен, чтобы считать расход и сумму за месяц.',
          primaryLabel: 'Добавить счётчик',
          onPrimary: () {},
          secondaryLabel: 'Ввести аренду',
          onSecondary: () {},
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('NightNavBar', () {
    const destinations = [
      NightNavDestination(icon: Icons.calendar_month, label: 'Месяц'),
      NightNavDestination(icon: Icons.speed, label: 'Счётчики'),
      NightNavDestination(icon: Icons.receipt_long, label: 'Счета'),
      NightNavDestination(icon: Icons.more_horiz, label: 'Ещё'),
    ];

    testWidgets('marks the active one and reports taps', (tester) async {
      var selected = 0;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.bottomCenter,
            child: NightNavBar(
              destinations: destinations,
              selectedIndex: selected,
              onSelected: (i) => setState(() => selected = i),
            ),
          ),
        ),
      );
      Color iconColor(IconData icon) =>
          tester.widget<Icon>(find.byIcon(icon)).color!;
      expect(iconColor(Icons.calendar_month), NightTokens.zakat.plateFrom);
      expect(iconColor(Icons.speed), NightTokens.textMuted);
      await tester.tap(find.text('Счётчики'));
      await tester.pump();
      expect(selected, 1);
      expect(iconColor(Icons.speed), NightTokens.zakat.plateFrom);
      expect(
        tester.getSize(find.byType(NightNavBar)).height,
        greaterThanOrEqualTo(64),
      );
    });

    testWidgets('cells are at least 48 and labels do not clip at 2.0', (
      tester,
    ) async {
      await _pump(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: NightNavBar(
            destinations: destinations,
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      for (final label in ['Месяц', 'Счётчики', 'Счета', 'Ещё']) {
        final cell = tester.getSize(
          find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
        );
        expect(cell.width, greaterThanOrEqualTo(48));
        expect(cell.height, greaterThanOrEqualTo(48));
      }
    });
  });
}
