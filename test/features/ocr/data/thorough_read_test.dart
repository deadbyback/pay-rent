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

OcrResult _picture(List<(String, double, double, double, double)> words) =>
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
    );

/// Reads what it is given, and the variants it is asked for.
class _Recognizer implements MeterTextRecognizer, VariantTextRecognizer {
  new(this.base, this.extra);

  final List<OcrResult> base;
  final List<OcrResult> extra;
  int reads = 0;
  final asked = <List<PrepVariant>>[];

  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) async {
    reads++;
    return base;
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

  test('a recognizer without variants reads as it does', () async {
    final results = await _PlainRecognizer().readThoroughly(
      '/tmp/a.jpg',
      frame: _frame,
      expectation: _expectation,
    );
    expect(results, hasLength(1));
  });
}
