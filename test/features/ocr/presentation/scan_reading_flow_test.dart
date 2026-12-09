import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/presentation/scan_screen.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/data/photo_date.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fake_photos.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

const _frame = ViewFrame(
  viewWidth: 400,
  viewHeight: 800,
  left: 28,
  top: 270,
  width: 344,
  height: 115,
);

class _FakeCamera implements MeterCamera {
  int shots = 0;
  final frames = <FrameRect?>[];
  final titles = <String?>[];
  final subtitles = <String?>[];
  final expectations = <ReadingExpectation?>[];

  /// What the next shots end with instead of a photo.
  ScanOutcome? outcome;

  @override
  Future<ScanOutcome?> capture(
    BuildContext context, {
    FrameRect? frame,
    String? title,
    String? subtitle,
    ReadingExpectation? expectation,
  }) async {
    shots++;
    frames.add(frame);
    titles.add(title);
    subtitles.add(subtitle);
    expectations.add(expectation);
    if (outcome case final outcome?) return outcome;
    return const ScanCapture(
      photoPath: '/tmp/meter-small.jpg',
      originalPath: '/tmp/meter-full.jpg',
      frame: _frame,
    );
  }
}

/// Answers with the words it was given, as if read from the photo.
class _FakeRecognizer implements MeterTextRecognizer {
  /// Each word is (text, left, top, width, height) on a 1000 × 300 crop.
  List<(String, double, double, double, double)> words = [];
  final paths = <String>[];
  final frames = <ViewFrame?>[];

  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) async {
    paths.add(photoPath);
    frames.add(frame);
    return [
      OcrResult(
        width: 1000,
        height: 300,
        lines: [
          for (final (text, l, t, w, h) in words)
            OcrLine(
              text,
              OcrBox(l, t, w, h),
              elements: [OcrElement(text, OcrBox(l, t, w, h))],
            ),
        ],
      ),
    ];
  }

  @override
  Future<List<OcrResult>> readPreview(
    PreviewFrame preview,
    ViewFrame frame, {
    int turn = 0,
  }) async => const [];
}

/// Keeps samples in memory.
class _FakeSamples implements RecognitionSamples {
  @override
  SampleConsent consent = SampleConsent.declined;
  final added = <RecognitionSample>[];

  @override
  bool uploads = false;

  @override
  void Function()? get onAdded => null;

  @override
  Future<void> setConsent({required bool granted, bool? upload}) async {
    consent = granted ? SampleConsent.granted : SampleConsent.declined;
    uploads = granted && (upload ?? true);
  }

  @override
  Future<void> setUploads({required bool on}) async => uploads = on;

  @override
  Future<List<Directory>> folders() async => const [];

  @override
  Future<void> add({
    required String photoPath,
    required ViewFrame frame,
    required RecognitionSample sample,
  }) async => added.add(sample);

  @override
  Future<int> count() async => added.length;

  @override
  Future<String> export(String outPath) async => outPath;

  @override
  Future<void> clear() async => added.clear();
}

void main() {
  late AppDatabase db;
  late DriftMeterRepository meters;
  late DriftReadingRepository readings;
  late Property property;
  late FakePhotoPicker picker;
  late _FakeCamera camera;
  late _FakeRecognizer recognizer;
  late _FakeSamples samples;
  late FakePhotoDateReader photoDates;

  setUp(() async {
    db = createTestDatabase();
    final ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    meters = DriftMeterRepository(db, ids, clock);
    readings = DriftReadingRepository(db, ids, clock);
    picker = FakePhotoPicker();
    camera = _FakeCamera();
    recognizer = _FakeRecognizer();
    samples = _FakeSamples();
    photoDates = FakePhotoDateReader();
  });

  tearDown(() => db.close());

  Future<Meter> addMeter() => meters.create(
    MeterDraft.defaultsFor(
      propertyId: property.id,
      type: MeterType.coldWater,
      installedAt: DateTime.utc(2026, 8),
      initialValue: Decimal.parse('100'),
    ),
  );

  Future<void> openForm(
    WidgetTester tester,
    Meter meter, {
    bool scan = false,
  }) async {
    await tester.pumpApp(
      database: db,
      overrides: [
        photoPickerProvider.overrideWithValue(picker),
        photoRepositoryProvider.overrideWithValue(FakePhotoRepository(db)),
        meterCameraProvider.overrideWithValue(camera),
        meterTextRecognizerProvider.overrideWithValue(recognizer),
        recognitionSamplesProvider.overrideWithValue(samples),
        photoDateReaderProvider.overrideWithValue(photoDates),
      ],
    );
    await tester.tapAndSettle(find.text('Meters'));
    await tester.tapKey('meters.tile.${meter.id}');
    if (scan) {
      await tester.tapKey('meterDetail.scan');
    } else {
      await tester.tapKey('meterDetail.addReading');
    }
  }

  String fieldText(WidgetTester tester, String key) => tester
      .widget<TextField>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(TextField),
        ),
      )
      .controller!
      .text;

  testWidgets('a scan fills the reading and saves it as scanned', (
    tester,
  ) async {
    final meter = await addMeter();
    recognizer.words = [
      ('No 2019123456', 20, 10, 260, 20),
      ('00104', 250, 110, 300, 80),
      ('234', 570, 120, 150, 60),
    ];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    expect(camera.shots, 1);
    expect(recognizer.paths, ['/tmp/meter-full.jpg']);
    expect(recognizer.frames.single, same(_frame));
    expect(fieldText(tester, 'reading.value'), '104.234');
    expect(find.byKey(const Key('reading.ocr.recognized')), findsOneWidget);
    expect(find.byKey(const Key('reading.photo.attached')), findsOneWidget);
    expect(find.text('Confirm reading'), findsOneWidget);
    expect(find.text('Retake'), findsOneWidget);
    expect(camera.titles.single, 'Cold water');
    expect(camera.subtitles.single, startsWith('Last 100'));

    await tester.tapKey('reading.save');
    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.value, Decimal.parse('104.234'));
    expect(saved.source, ReadingSource.ocr);
    expect(saved.photoId, isNotNull);
    expect(find.textContaining('Scanned'), findsOneWidget);
  });

  testWidgets('shows usage and cost before saving', (tester) async {
    final meter = await addMeter();
    await DriftChargeRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    ).create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.perUnit,
        title: 'Cold water',
        meterId: meter.id,
        price: Decimal.parse('30.38'),
        validFrom: DateTime.utc(2026),
      ),
    );
    recognizer.words = [
      ('00104', 250, 110, 300, 80),
      ('200', 570, 120, 150, 60),
    ];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    final facts = find.byKey(const Key('reading.facts'));
    expect(
      find.descendant(of: facts, matching: find.textContaining('+4.2')),
      findsOneWidget,
    );
    // 4.2 × 30.38 = 127.596
    expect(
      find.descendant(of: facts, matching: find.text('₴127.60')),
      findsOneWidget,
    );
  });

  testWidgets('the camera can hand over to the keyboard', (tester) async {
    final meter = await addMeter();
    recognizer.words = [('00104234', 250, 110, 450, 80)];
    await openForm(tester, meter);

    camera.outcome = const ScanTypeInstead();
    await tester.tapKey('reading.scan');
    expect(recognizer.paths, isEmpty);
    expect(find.byKey(const Key('reading.photo.attached')), findsNothing);
  });

  testWidgets('the camera knows what the reading should look like', (
    tester,
  ) async {
    final meter = await addMeter();
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    final expectation = camera.expectations.single!;
    expect(expectation.digits, meter.digits);
    expect(expectation.fractionDigits, meter.fractionDigits);
    expect(expectation.previous, Decimal.parse('100'));
  });

  testWidgets('a gallery photo read in the camera is used as read', (
    tester,
  ) async {
    final meter = await addMeter();
    await openForm(tester, meter);

    camera.outcome = ScanCapture(
      photoPath: '/tmp/gallery.jpg',
      originalPath: '/tmp/gallery.jpg',
      frame: const ViewFrame(
        viewWidth: 2048,
        viewHeight: 1536,
        left: 400,
        top: 600,
        width: 1200,
        height: 300,
      ),
      candidates: [
        ReadingCandidate(
          value: Decimal.parse('104.234'),
          text: '00104234',
          score: 8,
        ),
      ],
      fromGallery: true,
    );
    await tester.tapKey('reading.scan');
    // Already read with this frame: not read again.
    expect(recognizer.paths, isEmpty);
    expect(fieldText(tester, 'reading.value'), '104.234');
    expect(find.byKey(const Key('reading.photo.attached')), findsOneWidget);

    // A frame on a gallery photo is not where the camera should aim.
    await tester.enterKey('reading.value', '');
    camera.outcome = const ScanTypeInstead();
    await tester.tapKey('reading.scan');
    expect(camera.frames.last, isNull);

    await tester.enterKey('reading.value', '104.234');
    await tester.tapKey('reading.save');
    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.source, ReadingSource.ocr);
  });

  /// The date field sits below the fold. Jumps there rather than drags,
  /// since a drag over the drums rolls them.
  Future<void> scrollToDate(WidgetTester tester) async {
    final scrollable = find
        .ancestor(
          of: find.byKey(const Key('reading.value')),
          matching: find.byType(Scrollable),
        )
        .last;
    final position = tester.state<ScrollableState>(scrollable).position;
    for (var i = 0; i < 5; i++) {
      if (find.byKey(const Key('reading.date')).evaluate().isNotEmpty) break;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
    }
  }

  ScanCapture galleryCapture(String value) => ScanCapture(
    photoPath: '/tmp/gallery.jpg',
    originalPath: '/tmp/gallery.jpg',
    frame: _frame,
    candidates: [
      ReadingCandidate(value: Decimal.parse(value), text: value, score: 8),
    ],
    fromGallery: true,
  );

  testWidgets('an old gallery photo dates the new reading', (tester) async {
    final meter = await addMeter();
    photoDates.date = DateTime(2026, 10, 20, 9, 30);
    await openForm(tester, meter);

    camera.outcome = galleryCapture('103.5');
    await tester.tapKey('reading.scan');
    expect(photoDates.paths, ['/tmp/gallery.jpg']);
    await scrollToDate(tester);
    expect(find.text('Oct 20, 2026'), findsOneWidget);
    expect(find.text('Date from the photo'), findsOneWidget);

    await tester.tapKey('reading.save');
    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.takenAt, DateTime.utc(2026, 10, 20));
    final photo = await db.select(db.photos).getSingle();
    expect(photo.takenAt, DateTime(2026, 10, 20, 9, 30));
  });

  testWidgets('removing the photo takes its date away too', (tester) async {
    final meter = await addMeter();
    photoDates.date = DateTime(2026, 10, 20, 9, 30);
    await openForm(tester, meter);

    camera.outcome = galleryCapture('103.5');
    await tester.tapKey('reading.scan');
    await tester.tapKey('reading.photo.remove');
    await scrollToDate(tester);
    expect(find.text('Nov 29, 2026'), findsOneWidget);
    expect(find.text('Date from the photo'), findsNothing);
  });

  testWidgets('a photo date before the meter was installed is ignored', (
    tester,
  ) async {
    final meter = await addMeter();
    photoDates.date = DateTime(2026, 5, 2);
    await openForm(tester, meter);

    camera.outcome = galleryCapture('103.5');
    await tester.tapKey('reading.scan');
    await scrollToDate(tester);
    expect(find.text('Nov 29, 2026'), findsOneWidget);
    expect(find.text('Date from the photo'), findsNothing);
  });

  testWidgets('a camera shot keeps today as the date', (tester) async {
    final meter = await addMeter();
    photoDates.date = DateTime(2026, 10, 20);
    recognizer.words = [('00104', 250, 110, 300, 80)];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    expect(photoDates.paths, isEmpty);
    await scrollToDate(tester);
    expect(find.text('Nov 29, 2026'), findsOneWidget);
  });

  testWidgets('what the camera read live stands in for a blurred shot', (
    tester,
  ) async {
    final meter = await addMeter();
    // The shot itself reads nothing.
    recognizer.words = [];
    await openForm(tester, meter);

    camera.outcome = ScanCapture(
      photoPath: '/tmp/meter-small.jpg',
      originalPath: '/tmp/meter-full.jpg',
      frame: _frame,
      candidates: [
        ReadingCandidate(
          value: Decimal.parse('104.234'),
          text: '00104234',
          score: 8,
        ),
      ],
    );
    await tester.tapKey('reading.scan');
    // Nothing in the frame: the frame turned a quarter is read as well.
    expect(recognizer.paths, ['/tmp/meter-full.jpg', '/tmp/meter-full.jpg']);
    expect(recognizer.frames.last!.height, greaterThan(_frame.height));
    expect(fieldText(tester, 'reading.value'), '104.234');
  });

  testWidgets('Scan on the meter card opens the camera straight away', (
    tester,
  ) async {
    final meter = await addMeter();
    recognizer.words = [
      ('00104', 250, 110, 300, 80),
      ('234', 570, 120, 150, 60),
    ];
    await openForm(tester, meter, scan: true);

    expect(camera.shots, 1);
    expect(fieldText(tester, 'reading.value'), '104.234');
  });

  testWidgets('asks once to keep scanned digits and keeps them on yes', (
    tester,
  ) async {
    samples.consent = SampleConsent.notAsked;
    final meter = await addMeter();
    recognizer.words = [
      ('00104', 250, 110, 300, 80),
      ('234', 570, 120, 150, 60),
    ];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    await tester.enterKey('reading.value', '104,284');
    await tester.tapKey('reading.save');
    expect(find.text('Help improve recognition?'), findsOneWidget);
    await tester.tapKey('reading.samples.accept');

    expect(samples.consent, SampleConsent.granted);
    final sample = samples.added.single;
    expect(sample.confirmed, '104.284');
    expect(sample.source, 'ocr_edited');
    expect(sample.meterType, MeterType.coldWater.dbName);
    expect(sample.candidates.first.value, Decimal.parse('104.234'));
    expect(await readings.listByMeter(meter.id), hasLength(1));
  });

  testWidgets('keeps nothing when the user declines', (tester) async {
    samples.consent = SampleConsent.notAsked;
    final meter = await addMeter();
    recognizer.words = [
      ('00104', 250, 110, 300, 80),
      ('234', 570, 120, 150, 60),
    ];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    await tester.tapKey('reading.save');
    await tester.tapKey('reading.samples.decline');

    expect(samples.consent, SampleConsent.declined);
    expect(samples.added, isEmpty);
    expect(await readings.listByMeter(meter.id), hasLength(1));
  });

  testWidgets('a corrected scan is saved as corrected', (tester) async {
    final meter = await addMeter();
    recognizer.words = [
      ('00104', 250, 110, 300, 80),
      ('234', 570, 120, 150, 60),
    ];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    await tester.enterKey('reading.value', '104,284');
    await tester.tapKey('reading.save');

    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.value, Decimal.parse('104.284'));
    expect(saved.source, ReadingSource.ocrEdited);
  });

  testWidgets('says so when no digits are found and keeps the field empty', (
    tester,
  ) async {
    final meter = await addMeter();
    recognizer.words = [('WATER', 250, 110, 300, 80)];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    expect(find.byKey(const Key('reading.ocr.missed')), findsOneWidget);
    expect(fieldText(tester, 'reading.value'), isEmpty);

    await tester.enterKey('reading.value', '104');
    await tester.tapKey('reading.save');
    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.source, ReadingSource.manual);
  });

  testWidgets('a gallery photo is read only while the field is empty', (
    tester,
  ) async {
    final meter = await addMeter();
    recognizer.words = [('00104234', 250, 110, 450, 80)];
    await openForm(tester, meter);

    await tester.tapKey('reading.photo.gallery');
    expect(picker.lastSource, PhotoSource.gallery);
    expect(recognizer.paths, ['/tmp/meter.jpg']);
    expect(recognizer.frames.single, isNull);
    expect(fieldText(tester, 'reading.value'), '104.234');

    // The photo shows at the top of the form.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tapKey('reading.photo.remove');
    await tester.tapKey('reading.photo.gallery');
    expect(recognizer.paths, hasLength(1));
  });

  testWidgets('a chip swaps in another recognized value', (tester) async {
    final meter = await addMeter();
    // Two equally plausible numbers of the same size.
    recognizer.words = [
      ('00104234', 250, 60, 450, 70),
      ('00105111', 250, 170, 450, 70),
    ];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    expect(find.byKey(const Key('reading.ocr.1')), findsOneWidget);
    final first = fieldText(tester, 'reading.value');
    await tester.tapKey('reading.ocr.1');
    final second = fieldText(tester, 'reading.value');
    expect(second, isNot(first));
    expect(['104.234', '105.111'], contains(second));

    await tester.tapKey('reading.save');
    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.value.toString(), second);
    expect(saved.source, ReadingSource.ocr);
  });

  testWidgets('the frame is remembered for the meter', (tester) async {
    final meter = await addMeter();
    recognizer.words = [('00104234', 250, 110, 450, 80)];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    expect(camera.frames.single, isNull);
    await tester.enterKey('reading.value', '');
    await tester.tapKey('reading.scan');
    final remembered = camera.frames.last!;
    expect(remembered.left, closeTo(28 / 400, 1e-4));
    expect(remembered.top, closeTo(270 / 800, 1e-4));
    expect(remembered.width, closeTo(344 / 400, 1e-4));
    expect(remembered.height, closeTo(115 / 800, 1e-4));
  });

  testWidgets('unread red digits leave the whole part to complete', (
    tester,
  ) async {
    final meter = await addMeter();
    // The red drums came out as letters.
    recognizer.words = [('00104EE', 250, 110, 420, 80)];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    expect(fieldText(tester, 'reading.value'), '104.');
    expect(find.byKey(const Key('reading.ocr.partial')), findsOneWidget);

    await tester.enterKey('reading.value', '104.465');
    await tester.tapKey('reading.save');
    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.value, Decimal.parse('104.465'));
    expect(saved.source, ReadingSource.ocrEdited);
  });

  testWidgets('a scan below the previous reading warns instead of filling', (
    tester,
  ) async {
    final meter = await addMeter();
    // The previous reading was typed with a wrong digit: 6557 for 6357.
    final typo = await readings.create(
      ReadingDraft(
        meterId: meter.id,
        takenAt: DateTime.utc(2026, 11, 5),
        value: Decimal.parse('6557'),
      ),
    );
    recognizer.words = [('06357000', 250, 110, 480, 80)];
    await openForm(tester, meter);

    await tester.tapKey('reading.scan');
    expect(fieldText(tester, 'reading.value'), isEmpty);
    expect(find.byKey(const Key('reading.ocr.below')), findsOneWidget);
    expect(
      find.textContaining('was read: lower than the previous reading'),
      findsOneWidget,
    );

    await tester.tapKey('reading.ocr.below.edit');
    expect(find.byKey(const Key('reading.value')), findsOneWidget);
    expect(fieldText(tester, 'reading.value'), typo.value.toString());
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tapKey('reading.ocr.below.use');
    expect(fieldText(tester, 'reading.value'), '6357');
    expect(find.byKey(const Key('reading.ocr.below')), findsNothing);
  });

  testWidgets(
    'the below-previous banner fits a 360 dp phone with a large font',
    (tester) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final meter = await addMeter();
      await readings.create(
        ReadingDraft(
          meterId: meter.id,
          takenAt: DateTime.utc(2026, 11, 5),
          value: Decimal.parse('6557'),
        ),
      );
      recognizer.words = [('06357000', 250, 110, 480, 80)];
      await openForm(tester, meter);

      await tester.tapKey('reading.scan');
      expect(find.byKey(const Key('reading.ocr.below')), findsOneWidget);
      expect(find.byKey(const Key('reading.ocr.below.edit')), findsOneWidget);
      expect(find.byKey(const Key('reading.ocr.below.use')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
