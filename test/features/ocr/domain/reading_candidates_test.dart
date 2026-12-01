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

  test('a fraction read short fills in only the cubic meters', () {
    // 0 1124 797 with the red drums mid-turn: only one of them was read.
    final result = pickReadingCandidates(
      [
        picture([('011249', 200, 110, 350, 80)]),
      ],
      ReadingExpectation(
        digits: 5,
        fractionDigits: 3,
        previous: d('1124.102'),
        expectedUsage: d('0.6'),
      ),
    );
    expect(result.first.value.floor(), d('1124'));
    expect(result.first.isConfident, isFalse);
    expect(result.first.isWholeConfident, isTrue);
  });

  test('a short fraction split by colors is not filled in either', () {
    final result = pickReadingCandidates([
      coloredPicture([colored('011249', 200, 'bbbbbr')]),
    ], water);
    expect(result.first.value, d('1124.9'));
    expect(result.first.isConfident, isFalse);
  });

  test('mixed colors that don’t split cleanly are ignored', () {
    final result = pickReadingCandidates([
      coloredPicture([colored('01124465', 200, 'brbbbrrr')]),
    ], water);
    expect(result.first.value, d('1124.465'));
  });

  group('real ML Kit output on a Gross water meter (01124.465)', () {
    /// Lines as ML Kit read them; words split on spaces, side by side.
    OcrResult read(List<String> lines) {
      var top = 40.0;
      return OcrResult(
        width: 1000,
        height: 60.0 + 100 * lines.length,
        lines: [
          for (final line in lines)
            () {
              var left = 150.0;
              final elements = <OcrElement>[];
              for (final word in line.split(' ')) {
                final w = 60.0 * word.length;
                elements.add(OcrElement(word, OcrBox(left, top, w, 90)));
                left += w + 30;
              }
              top += 100;
              return OcrLine(
                line,
                elements.first.box.union(elements.last.box),
                elements: elements,
              );
            }(),
        ],
      );
    }

    final history = ReadingExpectation(
      digits: 5,
      fractionDigits: 3,
      previous: d('1124.102'),
      expectedUsage: d('0.4'),
    );

    void expectCubicMeters(List<ReadingCandidate> result) {
      expect(result, isNotEmpty);
      final best = result.first.value;
      expect(best.floor(), d('1124'), reason: '$result');
    }

    test('upright with glare', () {
      expectCubicMeters(
        pickReadingCandidates([
          read(['1.1:244EE']),
          read(['1. 1:2445B']),
          read(['2 1 1:244B 5']),
        ], history),
      );
    });

    test('upside down, read in the turned crop', () {
      expectCubicMeters(
        pickReadingCandidates([
          read(['21.1249E']),
          read(['1.1:24EB']),
          read(['1.1245B']),
          read(['1124EE']),
        ], history),
      );
    });

    test('on its side, the leading drum read as 9', () {
      final result = pickReadingCandidates([
        read(['911249E']),
        read(['911249E']),
      ], history);
      expectCubicMeters(result);
      // The red drums came out as letters: suggested, not filled in.
      expect(result.first.isConfident, isFalse);
    });

    test('a meter counted in whole cubic meters ignores the red drums', () {
      final result = pickReadingCandidates(
        [
          read(['911249E']),
          read(['21.1249E']),
        ],
        ReadingExpectation(
          digits: 5,
          fractionDigits: 0,
          previous: d('1121'),
          expectedUsage: d('3'),
        ),
      );
      expect(result.first.value, d('1124'));
      expect(result.first.isConfident, isTrue);
    });

    test('a whole gas meter photo with all its labels', () {
      final result = pickReadingCandidates(
        [
          read([
            'TSK 143/05-033',
            'Qmax 4mh',
            'Qmin 0,016 mh',
            'No 7562672-025-13-1',
            '0635 7,0 0 0 m3',
            'Pmax 50 kPa',
            'EN 1359:1998 /A1:2006',
          ]),
          read(['V 1.2 dm', '063 5 7.0 0 0 m3', 'KOBTeHb2029p']),
        ],
        ReadingExpectation(
          digits: 5,
          fractionDigits: 3,
          previous: d('6330'),
          expectedUsage: d('25'),
        ),
      );
      expect(result.first.value, d('6357'), reason: '$result');
    });

    test('labels on the dial never fill the field', () {
      final result = pickReadingCandidates([
        read(['Qn 1,5 m/h', '10 bar', '30°C', 'X0,0001']),
        read(['Q, 1,5 mh', '10 bar']),
        read(['a. 1,5 m h', '10 bar']),
      ], water);
      expect(result.where((c) => c.isConfident), isEmpty, reason: '$result');
    });
  });
}
