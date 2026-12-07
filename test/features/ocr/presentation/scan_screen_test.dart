import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/live_readings.dart';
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

  group('the live readout below the previous reading', () {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('wraps its warning on a 360 dp phone with a large font '
          '(${locale.languageCode})', (tester) async {
        tester.view
          ..physicalSize = const Size(360, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 300,
                    child: Center(
                      child: LiveReadout(
                        state: LiveState.unsure,
                        candidate: ReadingCandidate(
                          value: Decimal.parse('5455'),
                          text: '05455',
                          score: 0.5,
                          belowPrevious: true,
                        ),
                        expectation: ReadingExpectation(
                          digits: 5,
                          fractionDigits: 0,
                          previous: Decimal.parse('5555'),
                        ),
                        onTap: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('scan.live.below')), findsOneWidget);
        final caption = tester.renderObject<RenderParagraph>(
          find.byKey(const Key('scan.live.caption')),
        );
        // The warning spans more than one line, within the screen.
        expect(caption.size.height, greaterThan(caption.text.style!.fontSize!));
        final pill = tester.getRect(find.byKey(const Key('scan.live')));
        expect(pill.left, greaterThanOrEqualTo(16));
        expect(pill.right, lessThanOrEqualTo(360 - 16));
      });
    }
  });

  testWidgets('says so when the recognizer is broken, not "looking"', (
    tester,
  ) async {
    Future<void> show({required bool failed}) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: LiveReadout(
            state: LiveState.searching,
            candidate: null,
            expectation: const ReadingExpectation(digits: 5, fractionDigits: 0),
            failed: failed,
            onTap: () {},
          ),
        ),
      ),
    );

    await show(failed: false);
    expect(find.text('Looking for the digits…'), findsOneWidget);
    await show(failed: true);
    expect(find.textContaining('Recognition isn’t working'), findsOneWidget);
    expect(find.text('Looking for the digits…'), findsNothing);
  });

  testWidgets('shows a spinner while a photo is being read', (tester) async {
    Future<void> show({
      required LiveState state,
      ReadingCandidate? candidate,
      bool reading = false,
      bool failed = false,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: LiveReadout(
            state: state,
            candidate: candidate,
            expectation: const ReadingExpectation(digits: 5, fractionDigits: 3),
            reading: reading,
            failed: failed,
            onTap: () {},
          ),
        ),
      ),
    );
    final value = ReadingCandidate(
      value: Decimal.parse('1124.733'),
      text: '01124733',
      score: 3,
    );
    const spinner = Key('scan.live.spinner');

    // Nothing read yet: the camera just looks, a photo shows it is read.
    await show(state: LiveState.searching);
    expect(find.byKey(spinner), findsNothing);
    expect(find.text('Looking for the digits…'), findsOneWidget);
    await show(state: LiveState.searching, reading: true);
    expect(find.byKey(spinner), findsOneWidget);
    expect(find.text('Reading the photo…'), findsOneWidget);
    await show(state: LiveState.searching, failed: true);
    expect(find.byKey(spinner), findsNothing);

    // A value from before stays on show, marked as being read again.
    await show(state: LiveState.unsure, candidate: value);
    expect(find.byKey(spinner), findsNothing);
    expect(find.text('Reading the photo…'), findsNothing);
    await show(state: LiveState.unsure, candidate: value, reading: true);
    expect(find.byKey(spinner), findsOneWidget);
    expect(find.text('Reading the photo…'), findsOneWidget);
    expect(find.byKey(const Key('scan.live.value')), findsOneWidget);
  });
}
