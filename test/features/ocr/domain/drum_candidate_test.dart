import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/drum_candidate.dart';
import 'package:pay_rent/features/ocr/domain/drum_reading.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

DrumReading reading(List<int> digits, {List<int> unsure = const []}) =>
    DrumReading(
      digits: digits,
      confidences: [
        for (var i = 0; i < drumCount; i++)
          if (unsure.contains(i)) 0.5 else 0.99,
      ],
    );

ReadingExpectation expectation({Decimal? previous, int fraction = 3}) =>
    ReadingExpectation(digits: 5, fractionDigits: fraction, previous: previous);

ReadingCandidate ocr(String value) => ReadingCandidate(
  value: Decimal.parse(value),
  text: value,
  score: 6,
  sure: false,
);

void main() {
  const digits = [0, 1, 1, 2, 7, 6, 5, 6];

  group('DrumReading', () {
    test('reads the likeliest digit of each drum', () {
      final probabilities = [
        for (final d in digits)
          [
            for (var i = 0; i < 10; i++)
              if (i == d) 0.91 else 0.01,
          ],
      ];
      final read = DrumReading.fromProbabilities(probabilities);
      expect(read.digits, digits);
      expect(read.isSure, isTrue);
      expect(read.text, '01127.656');
      expect(read.value, Decimal.parse('1127.656'));
    });

    test('marks a drum it is not sure of with a question mark', () {
      final read = reading(digits, unsure: [7]);
      expect(read.isSure, isFalse);
      expect(read.isWholeSure, isTrue);
      expect(read.text, '01127.65?');
    });
  });

  group('withDrumReading', () {
    test('puts a sure reading before the recognizers', () {
      final result = withDrumReading(
        [ocr('1127.000')],
        reading(digits),
        expectation(),
      );
      expect(result.first.value, Decimal.parse('1127.656'));
      expect(result.first.isConfident, isTrue);
      expect(result, hasLength(2));
    });

    test('does not repeat the value the recognizer found too', () {
      final result = withDrumReading(
        [ocr('1127.656')],
        reading(digits),
        expectation(),
      );
      expect(result, hasLength(1));
      expect(result.first.isConfident, isTrue);
    });

    test('offers the whole part when nothing else was read', () {
      final result = withDrumReading(
        const [],
        reading(digits, unsure: [6, 7]),
        expectation(),
      );
      expect(result.single.value, Decimal.parse('1127'));
      expect(result.single.isWholeConfident, isTrue);
    });

    test('leaves what the recognizer read when the model is unsure', () {
      final found = [ocr('1127.000')];
      expect(
        withDrumReading(found, reading(digits, unsure: [7]), expectation()),
        found,
      );
    });

    test('is no use below the previous reading', () {
      final found = [ocr('1127.000')];
      expect(
        withDrumReading(
          found,
          reading(digits),
          expectation(previous: Decimal.parse('2000')),
        ),
        found,
      );
    });

    test('knows one layout: five black drums and three red', () {
      expect(
        withDrumReading(const [], reading(digits), expectation(fraction: 2)),
        isEmpty,
      );
    });

    test('does nothing without a reading', () {
      expect(withDrumReading(const [], null, expectation()), isEmpty);
    });
  });
}
