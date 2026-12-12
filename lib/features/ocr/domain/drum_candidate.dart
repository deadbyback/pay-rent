import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/ocr/domain/drum_reading.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

/// Score of a reading the drum model is sure of on every drum: above what
/// fills the field in without asking.
const double drumSureScore = 8;

/// Score of a reading whose black drums only are sure: the whole part is
/// filled in, the user types the red digits.
const double drumWholeScore = ReadingCandidate.confidentScore + 0.5;

/// Puts what the drum [reading] says among the [candidates] the text
/// recognizer found.
///
/// The model knows one layout: five black drums and three red ones. A
/// reading it is sure of on all eight drums comes first, over the
/// recognizer's. One sure of the black drums only is offered when the
/// recognizer found nothing; where the recognizer found something, it
/// stays, since it has the history to check a value against.
List<ReadingCandidate> withDrumReading(
  List<ReadingCandidate> candidates,
  DrumReading? reading,
  ReadingExpectation expectation,
) {
  if (reading == null ||
      expectation.digits != drumBlack ||
      expectation.fractionDigits != drumRed) {
    return candidates;
  }
  final value = reading.value;
  final previous = expectation.previous;
  if (previous != null && value < previous) return candidates;
  if (reading.isSure) {
    return [
      ReadingCandidate(value: value, text: _text(value), score: drumSureScore),
      for (final c in candidates)
        if (c.value != value) c,
    ];
  }
  if (reading.isWholeSure && candidates.isEmpty) {
    final whole = Decimal.fromBigInt(value.truncate().toBigInt());
    return [
      ReadingCandidate(
        value: whole,
        text: _text(whole),
        score: drumWholeScore,
        sure: false,
      ),
    ];
  }
  return candidates;
}

String _text(Decimal value) => value.toStringAsFixed(3);
