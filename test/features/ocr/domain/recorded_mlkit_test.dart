// Replays what ML Kit really returned for framed photos of real meters
// (recorded with integration_test/ocr_eval_test.dart on an emulator), so
// the candidate picker is tuned against real recognizer mistakes.
import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

List<OcrResult> recorded(String name) {
  final json = jsonDecode(
    File('test/fixtures/ocr/$name.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return [
    for (final r in json['results']! as List<Object?>)
      OcrResult.fromJson(r! as Map<String, Object?>),
  ];
}

Decimal d(String s) => Decimal.parse(s);

/// A meter with 5 + 3 drums, read a usual month after [previous].
ReadingExpectation month(String previous, String usage) => ReadingExpectation(
  digits: 5,
  fractionDigits: 3,
  previous: d(previous),
  expectedUsage: d(usage),
);

void main() {
  test('gas: white digits on black and red drums are filled in', () {
    final result = pickReadingCandidates(
      recorded('gas-elster-06357.000'),
      month('6330', '30'),
    );
    expect(result.first.value, d('6357'));
    expect(result.first.isConfident, isTrue);
  });

  test('gas far above a wrong previous reading: still the register read', () {
    // The previous reading was typed as 1011 while the meter shows 6357:
    // the whole register leads, doubtful, instead of a fragment of it
    // that lies below the previous reading.
    final result = pickReadingCandidates(
      recorded('gas-elster-06357.000'),
      month('1011', '30'),
    );
    expect(result.first.value, d('6357'));
    expect(result.first.isConfident, isFalse);
    expect(result.first.belowPrevious, isFalse);
  });

  group('water with half-turned red drums', () {
    for (final name in [
      'water-gross-01124.465-a-upright-glare',
      'water-gross-01124.465-b-upside-down',
      'water-gross-01124.465-c-vertical',
      'water-gross-01124.465-d-vertical',
      'water-gross-01124.797-f-upright',
    ]) {
      test('$name: cubic meters filled in, never a wrong fraction', () {
        final result = pickReadingCandidates(
          recorded(name),
          month('1121.8', '3'),
        );
        expect(result, isNotEmpty);
        final best = result.first;
        expect(best.value.floor(), d('1124'), reason: '$result');
        if (best.value != d('1124.465')) {
          expect(best.isConfident, isFalse, reason: '$best');
          // The whole part is still filled in, for the user to finish.
          expect(best.isWholeConfident, isTrue, reason: '$best');
        }
      });
    }
  });

  test('water: colors find the fraction although glare hid the zero', () {
    // ML Kit read "1.1:244EE": four black digits, then three red ones.
    final result = pickReadingCandidates(
      recorded('water-gross-01124.465-a-upright-glare'),
      const ReadingExpectation(digits: 5, fractionDigits: 3),
    );
    expect(result.first.value.floor(), d('1124'), reason: '$result');
  });

  test('gas below a mistyped previous reading: offered first, not filled', () {
    // The previous reading was typed as 6557: the drums' own value still
    // leads, with a warning, rather than a stray number above it.
    final result = pickReadingCandidates(
      recorded('gas-elster-06357.000'),
      month('6557', '30'),
    );
    final best = result.first;
    expect(best.value, d('6357'), reason: '$result');
    expect(best.belowPrevious, isTrue);
    expect(best.isConfident, isFalse);
    expect(best.isWholeConfident, isFalse);
  });
}
