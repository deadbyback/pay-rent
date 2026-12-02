import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/live_readings.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

const _expectation = ReadingExpectation(digits: 5, fractionDigits: 3);

/// One look that read [text] across the middle of a 1000 × 300 crop.
List<OcrResult> _look(String text) => [
  OcrResult(
    width: 1000,
    height: 300,
    lines: [
      OcrLine(
        text,
        const OcrBox(200, 110, 600, 80),
        elements: [OcrElement(text, const OcrBox(200, 110, 600, 80))],
      ),
    ],
  ),
];

void main() {
  test('a value is sure only once two looks agree', () {
    final live = LiveReadings(_expectation);
    expect(live.state, LiveState.searching);

    live.add(_look('01124797'));
    expect(live.candidates.first.value, Decimal.parse('1124.797'));
    expect(live.state, LiveState.unsure);

    live.add(_look('01124797'));
    expect(live.state, LiveState.sure);
  });

  test('a stray misread does not flip a settled value', () {
    final live = LiveReadings(_expectation)
      ..add(_look('01124797'))
      ..add(_look('01124797'))
      ..add(_look('01124797'))
      ..add(_look('01124791'));
    expect(live.candidates.first.value, Decimal.parse('1124.797'));
    expect(live.state, LiveState.sure);
  });

  test('a look without digits forgets the earlier ones', () {
    final live = LiveReadings(_expectation)
      ..add(_look('01124797'))
      ..add(_look('01124797'))
      ..add(_look('GROSS'));
    expect(live.state, LiveState.searching);
    expect(live.candidates, isEmpty);
  });

  test('unread red digits leave only the whole part', () {
    final live = LiveReadings(_expectation)
      ..add(_look('01124EE'))
      ..add(_look('01124EE'));
    expect(live.state, LiveState.partial);
  });

  test('candidates read live stand in for a weaker photo', () {
    ReadingCandidate c(String v, double score, {bool sure = true}) =>
        ReadingCandidate(
          value: Decimal.parse(v),
          text: v,
          score: score,
          sure: sure,
        );
    final live = [c('1124.797', 8)];
    expect(mergeCandidates([], live).single.value, Decimal.parse('1124.797'));
    expect(
      mergeCandidates([
        c('1124.7', 3),
        c('1124.797', 2),
      ], live).map((c) => c.value.toString()),
      ['1124.797', '1124.7'],
    );
    // A sure photo keeps the lead.
    expect(
      mergeCandidates([c('1124.798', 7)], live).first.value,
      Decimal.parse('1124.798'),
    );
    expect(mergeCandidates([c('1', 7)], const []).single.value, Decimal.one);
  });
}
