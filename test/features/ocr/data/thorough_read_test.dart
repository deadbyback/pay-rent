import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

const _frame = ViewFrame(
  viewWidth: 400,
  viewHeight: 800,
  left: 28,
  top: 270,
  width: 344,
  height: 115,
);

final _expectation = ReadingExpectation(
  digits: 5,
  fractionDigits: 3,
  previous: Decimal.parse('100'),
);

OcrResult _picture(
  List<(String, double, double, double, double)> words, {
  double? angle,
}) => OcrResult(
  width: 1000,
  height: 300,
  lines: [
    for (final (text, l, t, w, h) in words)
      OcrLine(
        text,
        OcrBox(l, t, w, h),
        angle: angle,
        elements: [OcrElement(text, OcrBox(l, t, w, h))],
      ),
  ],
);

/// Reads what it is given, and the variants it is asked for. Frames
/// taller than wide (the frame turned) read [turned], leveled crops read
/// [leveled].
class _Recognizer implements MeterTextRecognizer, VariantTextRecognizer {
  new(this.base, this.extra, {this.turned = const [], this.leveled = const []});

  final List<OcrResult> base;
  final List<OcrResult> extra;
  final List<OcrResult> turned;
  final List<OcrResult> leveled;
  int reads = 0;
  final asked = <List<PrepVariant>>[];
  final framesRead = <ViewFrame?>[];
  final deskews = <double>[];

  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) async {
    reads++;
    framesRead.add(frame);
    return frame != null && frame.height > frame.width ? turned : base;
  }

  @override
  Future<List<OcrResult>> readDeskewed(
    String photoPath, {
    required ViewFrame frame,
    required double degrees,
  }) async {
    deskews.add(degrees);
    return leveled;
  }

  @override
  Future<List<OcrResult>> readVariants(
    String photoPath, {
    ViewFrame? frame,
    List<PrepVariant> variants = const [PrepVariant.base],
  }) async {
    asked.add(variants);
    return extra;
  }

  @override
  Future<List<OcrResult>> readPreview(
    PreviewFrame preview,
    ViewFrame frame, {
    int turn = 0,
  }) async => const [];
}

/// A recognizer that only reads the app's own preparation.
class _PlainRecognizer implements MeterTextRecognizer {
  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) async => [
    _picture([('1', 10, 10, 20, 20)]),
  ];

  @override
  Future<List<OcrResult>> readPreview(
    PreviewFrame preview,
    ViewFrame frame, {
    int turn = 0,
  }) async => const [];
}

void main() {
  final sure = _picture([
    ('00123', 250, 110, 300, 80),
    ('456', 570, 120, 150, 60),
  ]);
  final vague = _picture([('1', 10, 10, 20, 20)]);
  final other = OcrResult(
    width: 1000,
    height: 300,
    variant: 'crop320',
    lines: _picture([('00123', 250, 110, 300, 80)]).lines,
  );

  test('a value sure enough is not looked for again', () async {
    final recognizer = _Recognizer([sure], [other]);
    final results = await recognizer.readThoroughly(
      '/tmp/a.jpg',
      frame: _frame,
      expectation: _expectation,
    );
    expect(results, [sure]);
    expect(recognizer.asked, isEmpty);
  });

  test(
    'otherwise the photo is read the other ways too, all together',
    () async {
      final recognizer = _Recognizer([vague], [other]);
      final results = await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: _expectation,
      );
      expect(results, [vague, other]);
      expect(recognizer.asked.single, fallbackVariants);
      expect(fallbackVariants, [
        PrepVariant.crop120,
        PrepVariant.crop320,
        PrepVariant.inverted,
      ]);
    },
  );

  test('a photo without a frame is read once', () async {
    final recognizer = _Recognizer([vague], [other]);
    final results = await recognizer.readThoroughly(
      '/tmp/a.jpg',
      expectation: _expectation,
    );
    expect(results, [vague]);
    expect(recognizer.asked, isEmpty);
  });

  test(
    'a first reading, with no previous one to check, is read once',
    () async {
      final recognizer = _Recognizer([vague], [other]);
      final results = await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: const ReadingExpectation(digits: 5, fractionDigits: 3),
      );
      expect(results, [vague]);
      expect(recognizer.asked, isEmpty);
    },
  );

  test('a recognizer without variants reads the frame, then turned', () async {
    final results = await _PlainRecognizer().readThoroughly(
      '/tmp/a.jpg',
      frame: _frame,
      expectation: _expectation,
    );
    // Nothing like a number in the frame: the frame turned is read too.
    expect(results, hasLength(2));
  });

  group('a meter that sits turned in the frame', () {
    final slanted = _picture([('1234', 250, 110, 300, 40)], angle: 30);
    final leveled = _picture([('00123', 250, 110, 300, 80)]);

    test('slanted digits are leveled and read again', () async {
      final recognizer = _Recognizer([slanted], [other], leveled: [leveled]);
      final results = await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: _expectation,
      );
      expect(recognizer.deskews.single, closeTo(-30, 0.001));
      expect(results.first, slanted);
      expect(results, contains(leveled));
      // The frame was not turned: there was a number in it.
      expect(recognizer.framesRead, [_frame]);
    });

    test('a value sure after leveling ends the search', () async {
      final recognizer = _Recognizer(
        [
          _picture([('123', 250, 110, 100, 40)], angle: 30),
        ],
        [other],
        leveled: [sure, sure],
      );
      final results = await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: _expectation,
      );
      expect(results, hasLength(3));
      expect(results.skip(1), [sure, sure]);
      expect(recognizer.asked, isEmpty);
    });

    test('a whole part read surely is not turned or leveled', () async {
      final wholeOnly = _picture([('00123', 250, 110, 300, 40)], angle: 30);
      final recognizer = _Recognizer([wholeOnly], [other]);
      await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: _expectation,
      );
      expect(recognizer.deskews, isEmpty);
      expect(recognizer.framesRead, [_frame]);
    });

    test('level digits are not leveled', () async {
      final level = _picture([('00123', 250, 110, 300, 40)], angle: 3);
      final recognizer = _Recognizer([level], [other]);
      await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: _expectation,
      );
      expect(recognizer.deskews, isEmpty);
    });

    test('with no number in the frame it is turned a quarter', () async {
      final recognizer = _Recognizer([vague], [other], turned: [sure, sure]);
      final results = await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: _expectation,
      );
      expect(results, [vague, sure, sure]);
      expect(recognizer.framesRead.last!.width, 115);
      expect(recognizer.framesRead.last!.height, 344);
      expect(recognizer.asked, isEmpty);
    });

    test('a turned frame that finds nothing leaves the rest to run', () async {
      final recognizer = _Recognizer([vague], [other]);
      final results = await recognizer.readThoroughly(
        '/tmp/a.jpg',
        frame: _frame,
        expectation: _expectation,
      );
      expect(results, [vague, other]);
      expect(recognizer.asked.single, fallbackVariants);
    });
  });
}
