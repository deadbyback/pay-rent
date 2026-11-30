import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/motion/entrance.dart';
import 'package:pay_rent/core/motion/motion.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.light,
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: child),
  ),
);

double _opacityAbove(WidgetTester tester, Finder finder) => tester
    .widget<FadeTransition>(
      find.ancestor(of: finder, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

void main() {
  testWidgets('Motion.of drops durations when animations are off', (
    tester,
  ) async {
    late Duration normal;
    late Duration reduced;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            normal = Motion.of(context, Motion.long);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            reduced = Motion.of(context, Motion.long);
            return const SizedBox();
          },
        ),
        reduceMotion: true,
      ),
    );
    expect(normal, Motion.long);
    expect(reduced, Duration.zero);
  });

  testWidgets('skeleton stays hidden while loading is quick', (tester) async {
    await tester.pumpWidget(_app(const SkeletonList()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_opacityAbove(tester, find.byType(ListView)), 0);

    await tester.pump(const Duration(milliseconds: 400));
    expect(_opacityAbove(tester, find.byType(ListView)), 1);

    // The pulse is finite, so the screen settles.
    await tester.pumpAndSettle();
  });

  testWidgets('state switcher cross-fades a new kind of content', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const StateSwitcher(child: Text('a'))));
    await tester.pumpWidget(_app(const StateSwitcher(child: Icon(Icons.home))));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('a'), findsOneWidget);
    expect(find.byIcon(Icons.home), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
  });

  testWidgets('list items enter one after another', (tester) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            Entrance(child: Text('first')),
            Entrance(index: 5, child: Text('sixth')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    final first = _opacityAbove(tester, find.text('first'));
    final sixth = _opacityAbove(tester, find.text('sixth'));
    expect(first, greaterThan(sixth));

    await tester.pumpAndSettle();
    expect(_opacityAbove(tester, find.text('sixth')), 1);
  });

  testWidgets('list items appear at once when animations are off', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const Entrance(index: 3, child: Text('item')), reduceMotion: true),
    );
    expect(_opacityAbove(tester, find.text('item')), 1);
  });
}
