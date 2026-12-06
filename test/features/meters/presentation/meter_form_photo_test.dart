import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/presentation/scan_screen.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/photo_date.dart';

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
  final titles = <String?>[];
  final expectations = <ReadingExpectation?>[];

  /// What the next shot ends with.
  ScanOutcome? outcome = const ScanCapture(
    photoPath: '/tmp/meter-small.jpg',
    originalPath: '/tmp/meter-full.jpg',
    frame: _frame,
  );

  @override
  Future<ScanOutcome?> capture(
    BuildContext context, {
    FrameRect? frame,
    String? title,
    String? subtitle,
    ReadingExpectation? expectation,
  }) async {
    titles.add(title);
    expectations.add(expectation);
    return outcome;
  }
}

/// Answers with the words it was given, as if read from the photo.
class _FakeRecognizer implements MeterTextRecognizer {
  /// Each word is (text, left, top, width, height) on a 1000 × 300 crop.
  List<(String, double, double, double, double)> words = [];
  final paths = <String>[];

  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) async {
    paths.add(photoPath);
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

ScanCapture _gallery(String value) => ScanCapture(
  photoPath: '/tmp/gallery.jpg',
  originalPath: '/tmp/gallery.jpg',
  frame: _frame,
  candidates: [
    ReadingCandidate(value: Decimal.parse(value), text: value, score: 8),
  ],
  fromGallery: true,
);

void main() {
  late AppDatabase db;
  late Property property;
  late _FakeCamera camera;
  late _FakeRecognizer recognizer;
  late FakePhotoDateReader photoDates;

  setUp(() async {
    db = createTestDatabase();
    property = await DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    camera = _FakeCamera();
    recognizer = _FakeRecognizer();
    photoDates = FakePhotoDateReader();
  });

  tearDown(() => db.close());

  Future<void> openNewMeter(WidgetTester tester) async {
    await tester.pumpApp(
      database: db,
      overrides: [
        photoRepositoryProvider.overrideWithValue(FakePhotoRepository(db)),
        meterCameraProvider.overrideWithValue(camera),
        meterTextRecognizerProvider.overrideWithValue(recognizer),
        photoDateReaderProvider.overrideWithValue(photoDates),
      ],
    );
    await tester.tapAndSettle(find.text('Meters'));
    await tester.tapKey('meters.addFirst');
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

  testWidgets('an old gallery photo fills the initial reading and date', (
    tester,
  ) async {
    photoDates.date = DateTime(2026, 9, 3, 18, 42);
    camera.outcome = _gallery('1124.797');
    await openNewMeter(tester);

    await tester.tapKey('meter.initial.scan');
    expect(camera.titles.single, 'Cold water');
    expect(camera.expectations.single?.previous, isNull);
    // Read in the camera already: not read again.
    expect(recognizer.paths, isEmpty);
    expect(fieldText(tester, 'meter.initial'), '1124.797');
    expect(find.byKey(const Key('meter.initial.photo')), findsOneWidget);
    expect(find.text('Sep 3, 2026'), findsOneWidget);
    expect(find.text('Date from the photo'), findsOneWidget);

    await tester.tapKey('meter.save');
    final row = await db.select(db.meters).getSingle();
    expect(row.initialValue, '1124.797');
    expect(row.installedAt, DateTime.utc(2026, 9, 3));
    final photo = await db.select(db.photos).getSingle();
    expect(row.initialPhotoId, photo.id);
    expect(photo.takenAt, DateTime(2026, 9, 3, 18, 42));
  });

  testWidgets('a camera shot is read and keeps today', (tester) async {
    recognizer.words = [
      ('01124', 250, 110, 300, 80),
      ('797', 570, 120, 150, 60),
    ];
    await openNewMeter(tester);

    await tester.tapKey('meter.initial.scan');
    expect(recognizer.paths, ['/tmp/meter-full.jpg']);
    expect(photoDates.paths, isEmpty);
    expect(fieldText(tester, 'meter.initial'), '1124.797');
    expect(find.text('Nov 29, 2026'), findsOneWidget);

    await tester.tapKey('meter.save');
    final row = await db.select(db.meters).getSingle();
    expect(row.initialPhotoId, isNotNull);
    expect(row.installedAt, DateTime.utc(2026, 11, 29));
  });

  testWidgets('removing the photo takes its date away too', (tester) async {
    photoDates.date = DateTime(2026, 9, 3);
    camera.outcome = _gallery('1124.797');
    await openNewMeter(tester);

    await tester.tapKey('meter.initial.scan');
    await tester.tapKey('meter.initial.photo.remove');
    expect(find.byKey(const Key('meter.initial.photo')), findsNothing);
    expect(find.text('Nov 29, 2026'), findsOneWidget);

    await tester.tapKey('meter.save');
    final row = await db.select(db.meters).getSingle();
    expect(row.initialPhotoId, isNull);
    // The value read off the photo stays: the user may still want it.
    expect(row.initialValue, '1124.797');
  });

  testWidgets('says so when no digits are found', (tester) async {
    await openNewMeter(tester);

    await tester.tapKey('meter.initial.scan');
    expect(
      find.text('Couldn’t read the digits. Enter the reading by hand.'),
      findsOneWidget,
    );
    expect(fieldText(tester, 'meter.initial'), '');
  });

  testWidgets('the camera handing over to the keyboard changes nothing', (
    tester,
  ) async {
    camera.outcome = const ScanTypeInstead();
    await openNewMeter(tester);

    await tester.tapKey('meter.initial.scan');
    expect(find.byKey(const Key('meter.initial.photo')), findsNothing);
  });

  testWidgets('a photo added to an existing meter is kept', (tester) async {
    final meter =
        await DriftMeterRepository(
          db,
          SequentialIdGenerator(),
          FakeClock(testNow),
        ).create(
          MeterDraft.defaultsFor(
            propertyId: property.id,
            type: MeterType.gas,
            installedAt: DateTime.utc(2026, 8),
            initialValue: Decimal.parse('6357'),
          ),
        );
    photoDates.date = DateTime(2026, 9, 3);
    camera.outcome = _gallery('6357');
    await tester.pumpApp(
      database: db,
      overrides: [
        photoRepositoryProvider.overrideWithValue(FakePhotoRepository(db)),
        meterCameraProvider.overrideWithValue(camera),
        meterTextRecognizerProvider.overrideWithValue(recognizer),
        photoDateReaderProvider.overrideWithValue(photoDates),
      ],
    );
    await tester.tapAndSettle(find.text('Meters'));
    await tester.tapKey('meters.tile.${meter.id}');
    await tester.tapKey('meterDetail.menu');
    await tester.tapKey('meterDetail.edit');

    await tester.tapKey('meter.initial.scan');
    await tester.tapKey('meter.save');
    final row = await db.select(db.meters).getSingle();
    expect(row.initialPhotoId, isNotNull);
    // Existing readings depend on the start date: a photo doesn't move it.
    expect(row.installedAt, DateTime.utc(2026, 8));
  });
}
