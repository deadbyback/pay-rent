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

  group('nothing doubtful is filled in', () {
    /// One line of words side by side: (text, left, width); all [height]
    /// px tall at [top].
    OcrLine line(
      List<(String, double, double)> words, {
      double top = 110,
      double height = 80,
    }) {
      final elements = [
        for (final (text, left, width) in words)
          OcrElement(text, OcrBox(left, top, width, height)),
      ];
      return OcrLine(
        words.map((w) => w.$1).join(' '),
        elements.first.box.union(elements.last.box),
        elements: elements,
      );
    }

    OcrResult lines(List<OcrLine> lines) =>
        OcrResult(width: 1000, height: 300, lines: lines);

    const power = ReadingExpectation(
      digits: 5,
      fractionDigits: 0,
      maxDigits: 6,
    );

    test('a number after a serial label is offered, not filled in', () {
      final result = pickReadingCandidates([
        lines([
          line([('Nr.', 300, 80), ('48213', 400, 300)]),
        ]),
      ], water);
      expect(result.first.value, d('48213'));
      expect(result.first.isConfident, isFalse);
      expect(result.first.doubtful, isTrue);
    });

    test('letters glued to the digits make a label', () {
      final result = pickReadingCandidates([
        lines([
          line([('SN48213', 300, 400)]),
        ]),
      ], water);
      expect(result.where((c) => c.isConfident), isEmpty, reason: '$result');
    });

    test('a unit glued to the digits is no label', () {
      final result = pickReadingCandidates([
        lines([
          line([('04821kWh', 300, 400)]),
        ]),
      ], power);
      expect(result.first.value, d('4821'));
      expect(result.first.isConfident, isTrue, reason: '$result');
    });

    test('small print far from the register is never filled in', () {
      final result = pickReadingCandidates([
        lines([
          line([('00352', 300, 300)], top: 40, height: 30),
          line([('817', 300, 200)], top: 150, height: 90),
        ]),
      ], water);
      final small = result.firstWhere((c) => c.value == d('352'));
      expect(small.doubtful, isTrue, reason: '$result');
      expect(small.isConfident, isFalse);
    });

    test('a number far longer than the drums is a serial', () {
      final result = pickReadingCandidates([
        lines([
          line([('85941540', 250, 500)]),
        ]),
      ], power);
      expect(result.where((c) => c.isConfident), isEmpty, reason: '$result');
    });

    test('two different values scored alike are left to the user', () {
      final result = pickReadingCandidates([
        lines([
          line([('04821', 100, 300)]),
          line([('07316', 600, 300)]),
        ]),
      ], power);
      expect(result.first.contested, isTrue, reason: '$result');
      expect(result.first.isConfident, isFalse);
      // Without fraction drums, the whole part is the value: not filled
      // in either.
      expect(result.first.isWholeConfident, isFalse);
    });

    test('a value read upside down too doesn’t dispute itself', () {
      final result = pickReadingCandidates([
        picture([('00169', 300, 120, 300, 80)]),
        picture([('00169', 300, 120, 300, 80)]),
        picture([('69100', 300, 120, 300, 80)]),
      ], const ReadingExpectation(digits: 5, fractionDigits: 0));
      expect(result.first.value, d('169'));
      expect(result.first.isConfident, isTrue, reason: '$result');
    });

    test('a value far from the history is offered, not filled in', () {
      final result = pickReadingCandidates(
        [
          picture([('00823', 300, 120, 300, 80)]),
        ],
        ReadingExpectation(
          digits: 5,
          fractionDigits: 3,
          previous: d('120.5'),
          expectedUsage: d('3'),
        ),
      );
      expect(result.first.value, d('823'));
      expect(result.first.isConfident, isFalse);
    });

    test('the meter’s own serial number is never a candidate', () {
      final result = pickReadingCandidates(
        [
          picture([('48213', 300, 20, 300, 80), ('00352', 300, 150, 300, 80)]),
        ],
        const ReadingExpectation(digits: 5, fractionDigits: 3, serial: '48213'),
      );
      expect(result.map((c) => c.value), isNot(contains(d('48213'))));
      expect(result.first.value, d('352'));
    });
  });

  group('electricity with a sixth digit', () {
    const power = ReadingExpectation(
      digits: 5,
      fractionDigits: 0,
      maxDigits: 6,
    );

    test('six whole digits are kept, not cut to five', () {
      final result = pickReadingCandidates(
        [
          picture([('168535', 250, 110, 480, 80)]),
        ],
        ReadingExpectation(
          digits: 5,
          fractionDigits: 0,
          maxDigits: 6,
          previous: d('168500'),
          expectedUsage: d('40'),
        ),
      );
      expect(result.first.value, d('168535'));
      expect(result.first.isConfident, isTrue, reason: '$result');
    });

    test('a point after the sixth digit marks a tenth', () {
      final result = pickReadingCandidates([
        picture([('168535,3', 250, 110, 560, 80)]),
      ], power);
      expect(result.first.value, d('168535'));
      expect(result.first.isConfident, isTrue, reason: '$result');
    });

    test('without history a sixth digit may be a tenth: both offered', () {
      final result = pickReadingCandidates([
        picture([('168535', 250, 110, 480, 80)]),
      ], power);
      expect(
        result.map((c) => c.value),
        containsAll([d('168535'), d('16853')]),
      );
      expect(result.first.isConfident, isFalse, reason: '$result');
    });
  });

  group('against a mistyped previous reading', () {
    final typo = ReadingExpectation(
      digits: 5,
      fractionDigits: 3,
      previous: d('6557'),
    );

    test('the register below it leads over a wild number above it', () {
      final result = pickReadingCandidates([
        picture([
          ('06357,000', 150, 110, 500, 80),
          ('41200,600', 150, 200, 500, 80),
        ]),
      ], typo);
      expect(result.first.value, d('6357'), reason: '$result');
      expect(result.first.belowPrevious, isTrue);
      expect(result.first.isConfident, isFalse);
      final wild = result.firstWhere((c) => c.value == d('41200.6'));
      expect(wild.isConfident, isFalse);
    });

    test('small label text never leads over the register', () {
      final result = pickReadingCandidates([
        picture([
          ('06357,000', 150, 110, 500, 80),
          ('8612,300', 700, 20, 160, 24),
        ]),
      ], typo);
      expect(result.first.value, d('6357'), reason: '$result');
      final label = result.firstWhere((c) => c.value == d('8612.3'));
      expect(label.fromLabel, isTrue);
      expect(label.isConfident, isFalse);
    });
  });

  group('a last drum caught between two digits', () {
    /// "01124102" read drum by drum: [lastBox] and [lastText] describe the
    /// last, red, drum; [tilt] moves each drum lower along the line.
    OcrResult drums({String lastText = '2', OcrBox? lastBox, double tilt = 0}) {
      const text = '0112410';
      final symbols = [
        for (var i = 0; i < text.length; i++)
          OcrSymbol(
            text[i],
            OcrBox(100.0 + 70 * i, 110 + tilt * i, 60, 80),
            redness: i < 5 ? 0 : 0.3,
          ),
        OcrSymbol(
          lastText,
          lastBox ?? OcrBox(100.0 + 70 * 7, 110 + tilt * 7, 60, 80),
          redness: 0.3,
        ),
      ];
      final box = OcrBox(100, 110, 70 * 8 - 10, 80 + tilt * 7);
      final word = '$text$lastText';
      return OcrResult(
        width: 1000,
        height: 300,
        lines: [
          OcrLine(
            word,
            box,
            elements: [OcrElement(word, box, symbols: symbols)],
          ),
        ],
      );
    }

    test('a steady drum fills the value, tilted text included', () {
      for (final tilt in [0.0, 6.0]) {
        final result = pickReadingCandidates([drums(tilt: tilt)], water);
        expect(result.first.value, d('1124.102'), reason: '$result');
        expect(result.first.isConfident, isTrue, reason: '$result');
      }
    });

    test('two digits stacked in one box read as the lower, as a chip', () {
      final result = pickReadingCandidates([drums(lastText: '23')], water);
      expect(result.first.value, d('1124.102'), reason: '$result');
      expect(result[1].value, d('1124.103'), reason: '$result');
      expect(result.first.isConfident, isFalse);
      // The whole part still fills; the user checks the red drum.
      expect(result.first.isWholeConfident, isTrue);
    });

    test('a 9 stacked on a 0 reads as 9 and the carry is the other chip', () {
      final result = pickReadingCandidates([drums(lastText: '90')], water);
      expect(result.first.value, d('1124.109'), reason: '$result');
      expect(result[1].value, d('1124.110'), reason: '$result');
      expect(result.first.isConfident, isFalse);
    });

    test('a last digit taller than the others offers the lower first', () {
      final result = pickReadingCandidates([
        drums(lastText: '3', lastBox: const OcrBox(590, 70, 60, 160)),
      ], water);
      expect(result.first.value, d('1124.102'), reason: '$result');
      expect(result[1].value, d('1124.103'), reason: '$result');
      expect(result.first.isConfident, isFalse);
      expect(result.first.isWholeConfident, isTrue);
    });

    test('a last digit off the line offers the lower first', () {
      final result = pickReadingCandidates([
        drums(lastText: '3', lastBox: const OcrBox(590, 150, 60, 80)),
      ], water);
      expect(result.first.value, d('1124.102'), reason: '$result');
      expect(result.first.isConfident, isFalse);
    });

    test('versions that differ by one in the last drum offer the lower', () {
      final result = pickReadingCandidates([
        picture([('01124', 250, 110, 300, 80), ('103', 570, 110, 150, 80)]),
        picture([('01124', 250, 110, 300, 80), ('102', 570, 110, 150, 80)]),
      ], water);
      expect(result.first.value, d('1124.102'), reason: '$result');
      expect(result[1].value, d('1124.103'), reason: '$result');
      expect(result.first.isConfident, isFalse);
      expect(result[1].isConfident, isFalse);
    });

    test('a short fraction is no step of the drum', () {
      final result = pickReadingCandidates([
        picture([('01124', 250, 110, 300, 80), ('10', 570, 110, 100, 80)]),
        picture([('01124', 250, 110, 300, 80), ('101', 570, 110, 150, 80)]),
      ], water);
      expect(result.first.value, d('1124.101'), reason: '$result');
    });
  });

  group('a whole-number meter with its last drum missing', () {
    final expectation = ReadingExpectation(
      digits: 5,
      fractionDigits: 0,
      previous: d('1241'),
      expectedUsage: d('3'),
    );

    test('guesses the last digit from the history, as a chip', () {
      final result = pickReadingCandidates([
        picture([('0124', 250, 110, 240, 80)]),
      ], expectation);
      // The two nearest to where the usual usage leads (1244).
      expect(result.where((c) => c.guessed).map((c) => c.value).toSet(), {
        d('1243'),
        d('1244'),
      }, reason: '$result');
      expect(result.first.guessed, isTrue);
      expect(result.first.isConfident, isFalse);
      expect(result.first.isWholeConfident, isFalse);
    });

    test('never guesses below the previous reading', () {
      final result = pickReadingCandidates([
        picture([('0124', 250, 110, 240, 80)]),
      ], expectation);
      expect(
        result.where((c) => c.guessed).every((c) => c.value >= d('1241')),
        isTrue,
        reason: '$result',
      );
    });

    test('a guess does not dispute a digit that was read', () {
      final result = pickReadingCandidates([
        picture([('01244', 250, 110, 300, 80)]),
        picture([('0124', 250, 110, 240, 80)]),
      ], expectation);
      expect(result.first.value, d('1244'), reason: '$result');
      expect(result.first.guessed, isFalse);
      expect(result.first.isConfident, isTrue, reason: '$result');
    });

    test('no history, no guess', () {
      final result = pickReadingCandidates([
        picture([('0124', 250, 110, 240, 80)]),
      ], const ReadingExpectation(digits: 5, fractionDigits: 0));
      expect(result.any((c) => c.guessed), isFalse);
    });
  });
}
