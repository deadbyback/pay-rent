import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

Decimal d(String s) => Decimal.parse(s);

/// A picture 1000 × 300 px; `words` are (text, left, top, width, height).
OcrResult picture(List<(String, double, double, double, double)> words) =>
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

const water = ReadingExpectation(digits: 5, fractionDigits: 3);

void main() {
  test('joins black and red drums into one value', () {
    final result = pickReadingCandidates([
      picture([('00123', 250, 110, 300, 80), ('456', 570, 120, 150, 60)]),
    ], water);
    expect(result.first.value, d('123.456'));
    expect(result.first.text, '00123456');
    expect(result.first.isConfident, isTrue);
  });

  test('prefers the big centered number over a serial number', () {
    final result = pickReadingCandidates([
      picture([
        ('No 2019123456', 20, 10, 260, 20),
        ('00352', 300, 120, 300, 80),
        ('2019', 800, 260, 80, 20),
      ]),
    ], water);
    expect(result.first.value, d('352'));
  });

  test('reads letters that look like digits', () {
    final result = pickReadingCandidates([
      picture([('0O1Z8', 300, 120, 300, 80)]),
    ], water);
    expect(result.first.value, d('128'));
  });

  test('a value below the previous one ranks low', () {
    final expectation = ReadingExpectation(
      digits: 5,
      fractionDigits: 3,
      previous: d('120'),
      expectedUsage: d('3'),
    );
    final result = pickReadingCandidates([
      picture([('00119', 300, 120, 300, 80)]),
      picture([('00121', 300, 120, 300, 80)]),
    ], expectation);
    expect(result.first.value, d('121'));
    expect(result.last.value, d('119'));
  });

  test('a usual consumption beats an unlikely jump', () {
    final expectation = ReadingExpectation(
      digits: 5,
      fractionDigits: 3,
      previous: d('120.5'),
      expectedUsage: d('3'),
    );
    final result = pickReadingCandidates([
      picture([('00123', 300, 120, 300, 80)]),
      picture([('00823', 300, 120, 300, 80)]),
    ], expectation);
    expect(result.first.value, d('123'));
  });

  test('keeps a decimal point that was read', () {
    const gas = ReadingExpectation(digits: 5, fractionDigits: 3);
    final result = pickReadingCandidates([
      picture([('01234,56', 300, 120, 300, 80)]),
    ], gas);
    expect(result.first.value, d('1234.56'));
  });

  test('a seven-segment display without fraction drums', () {
    const power = ReadingExpectation(digits: 6, fractionDigits: 0);
    final result = pickReadingCandidates([
      picture([('T 1', 100, 40, 40, 20), ('012345', 300, 120, 400, 80)]),
    ], power);
    expect(result.first.value, d('12345'));
  });

  test('the same value read in several versions gains', () {
    final once = pickReadingCandidates([
      picture([('00352', 300, 120, 300, 80)]),
    ], water);
    final twice = pickReadingCandidates([
      picture([('00352', 300, 120, 300, 80)]),
      picture([('00352', 300, 120, 300, 80)]),
    ], water);
    expect(twice.first.score, greaterThan(once.first.score));
  });

  test('words are not numbers', () {
    expect(
      pickReadingCandidates([
        picture([('SENSUS', 300, 120, 300, 80), ('m3', 650, 120, 60, 40)]),
      ], water),
      everyElement(
        isA<ReadingCandidate>().having(
          (c) => c.score,
          'score',
          lessThan(ReadingCandidate.confidentScore),
        ),
      ),
    );
    expect(pickReadingCandidates([picture([])], water), isEmpty);
  });

  OcrElement colored(String text, double left, String colors) {
    const width = 50.0;
    return OcrElement(
      text,
      OcrBox(left, 110, width * text.length, 80),
      symbols: [
        for (final (i, c) in text.split('').indexed)
          OcrSymbol(
            c,
            OcrBox(left + i * width, 110, width, 80),
            redness: colors[i] == 'r' ? 0.3 : 0.0,
          ),
      ],
    );
  }

  OcrResult coloredPicture(List<OcrElement> elements) => OcrResult(
    width: 1000,
    height: 300,
    lines: [
      for (final e in elements) OcrLine(e.text, e.box, elements: [e]),
    ],
  );

  test('colors split the fraction when glare hides a leading zero', () {
    // 0 1124 465: the first zero lost, so the length alone misleads.
    final result = pickReadingCandidates([
      coloredPicture([colored('1124465', 200, 'bbbbrrr')]),
    ], water);
    expect(result.first.value, d('1124.465'));
    expect(result.first.isConfident, isTrue);
  });

  test('without colors the same digits fill the drums from the left', () {
    final result = pickReadingCandidates([
      picture([('1124465', 200, 110, 350, 80)]),
    ], water);
    expect(result.first.value, d('11244.65'));
  });

  test('a colored reading close to the usual usage is confident', () {
    final result = pickReadingCandidates(
      [
        coloredPicture([colored('1124465', 200, 'bbbbrrr')]),
      ],
      ReadingExpectation(
        digits: 5,
        fractionDigits: 3,
        previous: d('1124.102'),
        expectedUsage: d('0.4'),
      ),
    );
    expect(result.first.value, d('1124.465'));
    expect(result.first.score, greaterThan(8));
  });

  test('mixed colors that don’t split cleanly are ignored', () {
    final result = pickReadingCandidates([
      coloredPicture([colored('01124465', 200, 'brbbbrrr')]),
    ], water);
    expect(result.first.value, d('1124.465'));
  });
}
