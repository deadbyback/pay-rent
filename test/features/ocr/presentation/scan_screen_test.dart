import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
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
    bool night = false,
    bool cameraDenied = false,
  }) async {
    if (cameraDenied) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/camera'),
            (_) async => throw PlatformException(code: 'CameraAccessDenied'),
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/camera'),
              null,
            ),
      );
    }
    final results = <ScanOutcome?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: night ? AppTheme.night(NightTokens.zakat) : AppTheme.light,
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

  testWidgets('Night: no camera leaves two ways forward', (tester) async {
    final results = await open(tester, night: true, cameraDenied: true);
    expect(find.byKey(const Key('scan.cameraDown')), findsOneWidget);
    expect(find.text('Camera isn’t available'), findsOneWidget);
    expect(find.byKey(const Key('scan.shoot')), findsNothing);

    await tester.tap(find.text('Choose a photo'));
    await tester.pump();
    expect(picker.lastSource, isNotNull);
    expect(find.byKey(const Key('scan.use')), findsOneWidget);
    expect(results, isEmpty);
  });

  testWidgets('Night: no camera still lets the user type', (tester) async {
    final results = await open(tester, night: true, cameraDenied: true);
    await tester.tap(find.text('Type it instead'));
    await tester.pumpAndSettle();
    expect(results.single, isA<ScanTypeInstead>());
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

  group('the readout while the camera is reading', () {
    Future<void> show(
      WidgetTester tester, {
      required LiveState state,
      required bool scanning,
      bool failed = false,
      bool noMotion = false,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: noMotion),
          child: child!,
        ),
        home: Scaffold(
          body: LiveReadout(
            state: state,
            scanning: scanning,
            failed: failed,
            candidate: state == LiveState.searching
                ? null
                : ReadingCandidate(
                    value: Decimal.parse('1124.733'),
                    text: '01124733',
                    score: 0.5,
                  ),
            expectation: const ReadingExpectation(digits: 5, fractionDigits: 3),
            onTap: () {},
          ),
        ),
      ),
    );

    testWidgets('spins next to "looking for the digits"', (tester) async {
      await show(tester, state: LiveState.searching, scanning: true);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Looking for the digits…'), findsOneWidget);
    });

    testWidgets('spins in place of the icon of an unsure guess', (
      tester,
    ) async {
      await show(tester, state: LiveState.unsure, scanning: true);
      expect(find.byKey(const Key('scan.live.spinner')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // The fraction isn't sure: left for the user, not shown as read.
      expect(find.text('01124.___'), findsOneWidget);
      expect(find.text('01124.733'), findsNothing);
    });

    testWidgets('does not spin once the value is sure', (tester) async {
      await show(tester, state: LiveState.sure, scanning: true);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('does not spin when the recognizer is broken', (tester) async {
      await show(
        tester,
        state: LiveState.searching,
        scanning: true,
        failed: true,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('does not spin when nothing is being read', (tester) async {
      await show(tester, state: LiveState.searching, scanning: false);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('stands still when animations are off', (tester) async {
      await show(
        tester,
        state: LiveState.searching,
        scanning: true,
        noMotion: true,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('says a photo is being read, over a value from before', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: LiveReadout(
              state: LiveState.unsure,
              scanning: true,
              reading: true,
              candidate: ReadingCandidate(
                value: Decimal.parse('1124.733'),
                text: '01124733',
                score: 0.5,
              ),
              expectation: const ReadingExpectation(
                digits: 5,
                fractionDigits: 3,
              ),
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('scan.live.spinner')), findsOneWidget);
      expect(find.text('Reading the photo…'), findsOneWidget);
      expect(find.text('01124.___'), findsOneWidget);
    });
  });

  testWidgets('shows a sure value with its fraction, an unsure one without', (
    tester,
  ) async {
    Future<void> show(LiveState state) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: LiveReadout(
            state: state,
            candidate: ReadingCandidate(
              value: Decimal.parse('1124.733'),
              text: '01124733',
              score: 3,
            ),
            expectation: const ReadingExpectation(digits: 5, fractionDigits: 3),
            onTap: () {},
          ),
        ),
      ),
    );

    // Each look takes the previous one's place after a short fade.
    Future<void> showAndSettle(LiveState state) async {
      await show(state);
      await tester.pump(const Duration(milliseconds: 400));
    }

    await showAndSettle(LiveState.sure);
    expect(find.text('01124.733'), findsOneWidget);
    await showAndSettle(LiveState.partial);
    expect(find.text('01124.___'), findsOneWidget);
    await showAndSettle(LiveState.unsure);
    expect(find.text('01124.___'), findsOneWidget);
    expect(find.text('01124.733'), findsNothing);
  });
}
