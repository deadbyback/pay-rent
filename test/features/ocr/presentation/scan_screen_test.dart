import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/presentation/scan_screen.dart';
import 'package:pay_rent/l10n/gen/app_localizations.dart';

import '../../../helpers/fake_photos.dart';

/// Reads nothing.
class _SilentRecognizer implements MeterTextRecognizer {
  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) async =>
      const [];

  @override
  Future<List<OcrResult>> readPreview(
    PreviewFrame preview,
    ViewFrame frame, {
    int turn = 0,
  }) async => const [];
}

void main() {
  late FakePhotoPicker picker;

  setUp(() => picker = FakePhotoPicker());

  /// Opens the scan screen over a page and returns how it was left.
  Future<List<ScanOutcome?>> open(
    WidgetTester tester, {
    ReadingExpectation? expectation,
  }) async {
    final results = <ScanOutcome?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await ScanScreenCamera(
                recognizer: _SilentRecognizer(),
                picker: picker,
              ).capture(
                context,
                title: 'Gas',
                subtitle: 'Last 3418.112 · Oct 28',
                expectation: expectation,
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

  testWidgets('opens a gallery photo in place of the camera', (tester) async {
    final results = await open(tester);
    await tester.tap(find.byKey(const Key('scan.gallery')));
    await tester.pump();
    expect(picker.lastSource, isNotNull);
    expect(find.byKey(const Key('scan.use')), findsOneWidget);
    expect(find.byKey(const Key('scan.shoot')), findsNothing);
    expect(find.textContaining('Drag the photo'), findsOneWidget);

    await tester.tap(find.byKey(const Key('scan.camera')));
    await tester.pump();
    expect(find.byKey(const Key('scan.shoot')), findsOneWidget);
    expect(results, isEmpty);
  });

  testWidgets('stays on the camera when no photo is picked', (tester) async {
    picker.path = null;
    await open(tester);
    await tester.tap(find.byKey(const Key('scan.gallery')));
    await tester.pump();
    expect(find.byKey(const Key('scan.shoot')), findsOneWidget);
  });

  testWidgets('says it is looking for digits while nothing reads', (
    tester,
  ) async {
    await open(
      tester,
      expectation: const ReadingExpectation(digits: 5, fractionDigits: 3),
    );
    expect(find.text('Looking for the digits…'), findsOneWidget);
  });

  testWidgets('reads nothing live without an expectation', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('scan.live')), findsNothing);
  });

  testWidgets('hands over to typing', (tester) async {
    final results = await open(tester);
    await tester.tap(find.byKey(const Key('scan.type')));
    await tester.pumpAndSettle();
    expect(results.single, isA<ScanTypeInstead>());
  });
}
