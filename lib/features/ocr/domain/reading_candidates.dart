import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';

/// A value the recognized text may hold, with how likely it is.
class ReadingCandidate {
  const new({
    required this.value,
    required this.text,
    required this.score,
    this.sure = true,
  });

  final Decimal value;

  /// The digits as read, before any correction.
  final String text;
  final double score;

  /// False when the fraction (red drums) wasn't read in full: some digits
  /// were letters taken for digits, or some drums are missing. Then only
  /// the whole part is filled in and the value is only suggested.
  final bool sure;

  /// Good enough to fill the field without asking.
  bool get isConfident => sure && score >= confidentScore;

  /// The whole part is good enough to fill in, but the fraction was
  /// guessed: the user types the red digits.
  bool get isWholeConfident => !sure && score >= confidentScore;

  /// Below it a candidate is only offered as a suggestion.
  static const confidentScore = 5.0;

  @override
  String toString() => 'ReadingCandidate($value, "$text", $score)';
}

/// What a meter reading looks like, for judging candidates.
class ReadingExpectation {
  const new({
    required this.digits,
    required this.fractionDigits,
    this.previous,
    this.expectedUsage,
  });

  /// Whole-number drums of the meter.
  final int digits;

  /// Fraction drums (usually red).
  final int fractionDigits;

  /// The previous value: a reading is never below it.
  final Decimal? previous;

  /// Consumption expected since [previous], from the meter's history.
  final Decimal? expectedUsage;
}

/// Letters that recognizers commonly read instead of digits on drums and
/// seven-segment displays.
const Map<String, String> _lookalikes = {
  'O': '0', 'o': '0', 'Q': '0', 'D': '0', 'U': '0', //
  'I': '1', 'l': '1', 'i': '1', '|': '1', '!': '1', 'L': '1', //
  'Z': '2', 'z': '2', //
  'E': '3', //
  'A': '4', //
  'S': '5', 's': '5', //
  'b': '6', 'G': '6', //
  'T': '7', //
  'B': '8', //
  'g': '9', 'q': '9',
};

/// Marks between drums, glare and dirt that come out as punctuation.
const _ignored = {
  ' ', '-', '_', "'", '"', '`', '‘', '’', '*', '°', ':', ';', '(', ')', //
};

/// Share of red pixels above which a character counts as a red (fraction)
/// drum: red digits on white cover about a fifth of their box, white
/// digits on red most of it, black digits none.
const redShare = 0.12;

/// One element read as digits.
class _Digits {
  new(
    this.digits,
    this.separator,
    this.substitutions,
    this.box,
    this.reds,
    this.guessed,
  );

  final String digits;

  /// Position of a decimal point among [digits], if one was read.
  final int? separator;
  final int substitutions;
  final OcrBox box;

  /// For each digit, whether it is red; `null` where unknown.
  final List<bool?> reds;

  /// For each digit, whether it was a letter taken for a digit.
  final List<bool> guessed;

  /// This run, and the same with a zero for its first digit: the leading
  /// drum of a young meter often stands between 9 and 0 and is read as
  /// 9, 2 or 1. The guess costs a substitution.
  List<_Digits> withLeadingZero(int whole) => [
    this,
    if (digits.length >= whole && digits[0] != '0')
      _Digits(
        '0${digits.substring(1)}',
        separator,
        substitutions + 2,
        box,
        reds,
        guessed,
      ),
  ];

  /// Where black digits turn red, if the colors are known and split
  /// cleanly into black then red.
  int? get colorSplit {
    if (reds.any((r) => r == null)) return null;
    final first = reds.indexOf(true);
    if (first <= 0) return null;
    if (reds.skip(first).any((r) => r == false)) return null;
    return first;
  }
}

_Digits? _readElement(OcrElement element) {
  // Characters with their color, when the recognizer gave them one by one.
  final chars = element.symbols.isNotEmpty
      ? [
          for (final s in element.symbols)
            for (final c in s.text.split(''))
              (c, s.redness == null ? null : s.redness! >= redShare),
        ]
      : [for (final c in element.text.split('')) (c, null)];
  final out = StringBuffer();
  final reds = <bool?>[];
  final guessed = <bool>[];
  int? separator;
  var substitutions = 0;
  var other = 0;
  for (final (char, red) in chars) {
    if (RegExp(r'\d').hasMatch(char)) {
      out.write(char);
      reds.add(red);
      guessed.add(false);
    } else if (char == '.' || char == ',') {
      if (out.isNotEmpty) separator ??= out.length;
    } else if (_lookalikes[char] case final digit?) {
      out.write(digit);
      reds.add(red);
      guessed.add(true);
      substitutions++;
    } else if (!_ignored.contains(char)) {
      other++;
    }
  }
  final digits = out.toString();
  if (digits.isEmpty) return null;
  // Mostly letters: a word, not a number.
  if (substitutions + other > digits.length - substitutions && other > 0) {
    return null;
  }
  if (substitutions > digits.length / 2) return null;
  return _Digits(
    digits,
    separator == digits.length ? null : separator,
    substitutions,
    element.box,
    reds,
    guessed,
  );
}

/// Numbers in one picture: elements on a row next to each other are
/// joined, since drums are often read one by one.
List<_Digits> _runs(OcrResult result) {
  final elements = [
    for (final line in result.lines)
      if (line.elements.isEmpty)
        OcrElement(line.text, line.box)
      else
        ...line.elements,
  ];
  final read = [for (final e in elements) ?_readElement(e)];
  final rows = <List<_Digits>>[];
  for (final d in read) {
    final row = rows.where((r) => r.first.box.sameRow(d.box)).firstOrNull;
    if (row == null) {
      rows.add([d]);
    } else {
      row.add(d);
    }
  }
  final runs = <_Digits>[];
  for (final row in rows) {
    row.sort((a, b) => a.box.left.compareTo(b.box.left));
    runs.addAll(row);
    var current = row.first;
    for (final next in row.skip(1)) {
      final gap = next.box.left - current.box.right;
      final height = math.max(current.box.height, next.box.height);
      if (gap > 1.5 * height) {
        current = next;
        continue;
      }
      final joined = _Digits(
        current.digits + next.digits,
        current.separator ??
            (next.separator == null
                ? null
                : current.digits.length + next.separator!),
        current.substitutions + next.substitutions,
        current.box.union(next.box),
        [...current.reds, ...next.reds],
        [...current.guessed, ...next.guessed],
      );
      runs.add(joined);
      current = joined;
    }
  }
  return runs;
}

/// Ways to read [run] as a value of a meter with [e]'s drums, with how
/// well each fits the drum layout and where among the run's digits the
/// fraction starts.
Iterable<(Decimal, double, int)> _interpret(
  _Digits run,
  ReadingExpectation e,
) sync* {
  final d = run.digits;
  final whole = e.digits;
  final fraction = e.fractionDigits;
  Decimal parse(String integer, String frac) =>
      Decimal.parse(frac.isEmpty ? integer : '$integer.$frac');

  // Black drums then red ones: the colors tell where the fraction starts,
  // even when a leading zero was lost to glare.
  if (run.colorSplit case final split?) {
    final integer = d.substring(0, split);
    final frac = d.substring(split);
    if (integer.length <= whole && frac.length <= fraction) {
      yield (parse(integer, frac), frac.length == fraction ? 3.5 : 2.5, split);
      return;
    }
  }
  // A point read early in the number is glare or a drum edge, not the
  // decimal point: read the digits by the drum layout instead.
  if (run.separator case final sep? when sep >= whole - 2) {
    final integer = d.substring(0, sep);
    var frac = d.substring(sep);
    if (frac.length > fraction) frac = frac.substring(0, fraction);
    if (integer.length <= whole) {
      yield (parse(integer, frac), integer.length == whole ? 3 : 2, sep);
    }
    return;
  }
  if (d.length == whole + fraction) {
    yield (parse(d.substring(0, whole), d.substring(whole)), 3, whole);
  } else if (d.length > whole && d.length < whole + fraction) {
    yield (parse(d.substring(0, whole), d.substring(whole)), 2.5, whole);
  } else if (d.length == whole) {
    yield (parse(d, ''), 2, d.length);
  } else if (d.length < whole) {
    // Short numbers are labels (Qn 1,5, 10 bar), not readings.
    yield (parse(d, ''), d.length >= whole - 1 ? 1 : -3, d.length);
  } else {
    // Too long: red drums the meter doesn't count, a stray mark at the
    // end, or a serial number.
    yield (
      parse(d.substring(0, whole), d.substring(whole, whole + fraction)),
      fraction == 0 && d.length - whole <= 3 ? 2 : 0,
      whole,
    );
  }
}

double _plausibility(Decimal value, ReadingExpectation e) {
  final previous = e.previous;
  if (previous == null) return 0;
  if (value < previous) return -4;
  final usage = (value - previous).toDouble();
  final expected = e.expectedUsage?.toDouble();
  if (expected != null && expected > 0) {
    final ratio = usage / expected;
    return ratio <= 3 ? 3 - ratio / 2 : -1;
  }
  // No history yet: anything not far beyond the previous value.
  return usage <= previous.toDouble() * 0.5 + 100 ? 1.5 : -1;
}

/// Ranks the numbers in [results] (the same meter, recognized in one or
/// more versions of the picture) as readings, best first.
List<ReadingCandidate> pickReadingCandidates(
  List<OcrResult> results,
  ReadingExpectation expectation, {
  int limit = 5,
}) {
  final best = <Decimal, ReadingCandidate>{};
  final votes = <Decimal, int>{};
  for (final result in results) {
    final runs = _runs(result);
    if (runs.isEmpty) continue;
    final tallest = runs.map((r) => r.box.height).reduce(math.max);
    final seen = <Decimal>{};
    for (final run in [
      for (final r in runs) ...r.withLeadingZero(expectation.digits),
    ]) {
      for (final (value, layout, fracStart) in _interpret(run, expectation)) {
        final fractionGuessed = run.guessed
            .skip(fracStart)
            .take(expectation.fractionDigits)
            .any((g) => g);
        // Fewer fraction digits than drums: the red drums were mid-turn or
        // lost, and the ones read can't be trusted to fill the field.
        final fractionShort =
            run.digits.length - fracStart < expectation.fractionDigits;
        final size = tallest <= 0 ? 0 : 2 * run.box.height / tallest;
        final dx = result.width <= 0
            ? 0
            : (run.box.centerX - result.width / 2).abs() / (result.width / 2);
        final dy = result.height <= 0
            ? 0
            : (run.box.centerY - result.height / 2).abs() / (result.height / 2);
        final centrality = 1 - (dx + dy) / 2;
        final score =
            layout +
            size +
            centrality.clamp(0, 1) -
            0.5 * run.substitutions +
            _plausibility(value, expectation);
        final candidate = ReadingCandidate(
          value: value,
          text: run.digits,
          score: score,
          sure: !fractionGuessed && !fractionShort,
        );
        if (best[value] case final old? when old.score >= score) {
          // Keep the better reading of the same value.
        } else {
          best[value] = candidate;
        }
        if (seen.add(value)) votes[value] = (votes[value] ?? 0) + 1;
      }
    }
  }
  final ranked = [
    for (final MapEntry(key: value, value: c) in best.entries)
      ReadingCandidate(
        value: c.value,
        text: c.text,
        // Read the same in several versions of the picture: more likely.
        score: c.score + 0.75 * math.min((votes[value] ?? 1) - 1, 2),
        sure: c.sure,
      ),
  ]..sort((a, b) => b.score.compareTo(a.score));
  return ranked.take(limit).toList();
}

/// The candidates of a photo, with those the live camera read before the
/// shot. The photo's best stays first while it is at least as sure as the
/// camera's; otherwise the camera's sure value leads (the hand moved at
/// the shutter, glare came and went). Each value appears once.
List<ReadingCandidate> mergeCandidates(
  List<ReadingCandidate> photo,
  List<ReadingCandidate> live, {
  int limit = 3,
}) {
  if (live.isEmpty) return photo;
  int rank(ReadingCandidate? c) => c == null
      ? 0
      : c.isConfident
      ? 2
      : (c.isWholeConfident ? 1 : 0);
  final first = rank(live.first) > rank(photo.firstOrNull)
      ? [...live, ...photo]
      : [...photo, ...live];
  final seen = <Decimal>{};
  return [
    for (final c in first)
      if (seen.add(c.value)) c,
  ].take(limit).toList();
}
