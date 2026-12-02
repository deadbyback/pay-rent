import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/welcome/presentation/widgets/app_logo.dart';
import 'package:pay_rent/features/welcome/presentation/widgets/welcome_intro.dart';

Widget _app({bool reduced = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 800),
      disableAnimations: reduced,
    ),
    child: Scaffold(
      body: WelcomeIntro(
        child: Column(
          children: [
            const IntroLogoSlot(),
            IntroItem(
              index: 0,
              child: TextButton(
                key: const Key('start'),
                onPressed: () {},
                child: const Text('Start'),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

double _opacityOf(WidgetTester tester, Finder finder) => tester
    .widget<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets(
    'the entrance ends with the logo in its place and the content shown',
    (tester) async {
      await tester.pumpWidget(_app());

      // Starts like the system splash: content hidden, logo drawn on top.
      expect(_opacityOf(tester, find.byKey(const Key('start'))), 0);
      expect(find.byType(AppLogo), findsNothing);

      await tester.pump(WelcomeIntro.duration ~/ 2);
      expect(_opacityOf(tester, find.byKey(const Key('start'))), 0);

      await tester.pumpAndSettle();
      expect(find.byType(AppLogo), findsOneWidget);
      expect(_opacityOf(tester, find.byKey(const Key('start'))), 1);
    },
  );

  testWidgets('a tap skips the entrance', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();

    expect(find.byType(AppLogo), findsOneWidget);
    expect(_opacityOf(tester, find.byKey(const Key('start'))), 1);
  });

  testWidgets('with animations off the splash only fades', (tester) async {
    await tester.pumpWidget(_app(reduced: true));

    // Nothing moves: the screen is already in place under the fading splash.
    expect(find.byType(AppLogo), findsOneWidget);
    expect(_opacityOf(tester, find.byKey(const Key('start'))), 1);

    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == LogoColors.tile,
      ),
      findsNothing,
    );
  });
}
