import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/features/ocr/presentation/scan_screen.dart';
import 'package:pay_rent/l10n/gen/app_localizations.dart';

void main() {
  /// Opens the scan screen over a page and returns how it was left.
  Future<List<ScanOutcome?>> open(WidgetTester tester) async {
    final results = <ScanOutcome?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await const ScanScreenCamera().capture(
                context,
                title: 'Gas',
                subtitle: 'Last 3418.112 · Oct 28',
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('names the meter and what it showed last time', (tester) async {
    await open(tester);
    expect(find.text('Gas'), findsOneWidget);
    expect(find.text('Last 3418.112 · Oct 28'), findsOneWidget);
    expect(find.byKey(const Key('scan.rotate')), findsOneWidget);
    expect(find.byKey(const Key('scan.torch')), findsOneWidget);
  });

  testWidgets('hands over to the gallery', (tester) async {
    final results = await open(tester);
    await tester.tap(find.byKey(const Key('scan.gallery')));
    await tester.pumpAndSettle();
    expect(results.single, isA<ScanFromGallery>());
  });

  testWidgets('hands over to typing', (tester) async {
    final results = await open(tester);
    await tester.tap(find.byKey(const Key('scan.type')));
    await tester.pumpAndSettle();
    expect(results.single, isA<ScanTypeInstead>());
  });
}
