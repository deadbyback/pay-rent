import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension Interactions on WidgetTester {
  /// Scrolls [finder] into view if it is in a list, taps it and waits for
  /// animations and database streams to settle.
  Future<void> tapAndSettle(Finder finder) async {
    final scrollable = find.ancestor(
      of: finder,
      matching: find.byType(Scrollable),
    );
    if (scrollable.evaluate().isNotEmpty) {
      await scrollUntilVisible(
        finder.hitTestable(),
        100,
        scrollable: scrollable.first,
      );
    }
    await tap(finder);
    await pumpAndSettle();
  }

  Future<void> tapKey(String key) => tapAndSettle(find.byKey(Key(key)));

  Future<void> enterKey(String key, String text) =>
      enterText(find.byKey(Key(key)), text);
}
