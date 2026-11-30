import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  test('a sample holds the truth and the guesses, but no place', () {
    final sample = RecognitionSample(
      meterType: 'cold_water',
      digits: 5,
      fractionDigits: 3,
      confirmed: '104.284',
      source: 'ocr_edited',
      candidates: [
        ReadingCandidate(
          value: Decimal.parse('104.234'),
          text: '00104 234',
          score: 7.456,
        ),
      ],
    );
    expect(sample.toJson(DateTime.utc(2026, 11, 29, 10)), {
      'format': 1,
      'meterType': 'cold_water',
      'digits': 5,
      'fractionDigits': 3,
      'confirmed': '104.284',
      'source': 'ocr_edited',
      'candidates': [
        {'value': '104.234', 'text': '00104 234', 'score': 7.46},
      ],
      'takenOn': '2026-11-29',
    });
  });

  test('consent is remembered; count and clear work on the folder', () async {
    final root = Directory.systemTemp.createTempSync('samples');
    addTearDown(() => root.deleteSync(recursive: true));
    final samples = RecognitionSamples(
      await createTestPreferences(),
      () async => Directory(p.join(root.path, 'recognition')),
      FakeClock(testNow),
    );
    expect(samples.consent, SampleConsent.notAsked);
    expect(await samples.count(), 0);

    await samples.setConsent(granted: true);
    expect(samples.consent, SampleConsent.granted);
    await samples.setConsent(granted: false);
    expect(samples.consent, SampleConsent.declined);

    Directory(p.join(root.path, 'recognition', '1'))
        .createSync(recursive: true);
    expect(await samples.count(), 1);
    await samples.clear();
    expect(await samples.count(), 0);
  });
}
