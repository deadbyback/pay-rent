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
    this.doubtful = false,
    this.contested = false,
    this.wholeContested = false,
    this.belowPrevious = false,
    this.fromLabel = false,
    this.guessed = false,
    this.farAbove = false,
  });

  final Decimal value;

  /// The digits as read, before any correction.
  final String text;
  final double score;

  /// False when the fraction (red drums) wasn't read in full: some digits
  /// were letters taken for digits, or some drums are missing. Then only
  /// the whole part is filled in and the value is only suggested.
  final bool sure;

  /// The number looks like something other than the reading: a serial or
  /// type label (letters or a label word next to it, far more digits than
  /// the drums), or a value far from what the meter's history expects.
  /// It is only offered, never filled in.
  final bool doubtful;

  /// Another value scored nearly as well: the user picks.
  final bool contested;

  /// Another value with a different whole part scored nearly as well.
  final bool wholeContested;

  /// Less than the previous reading: offered with a warning, never filled
  /// in (the previous reading may be a typo, or the digits misread).
  final bool belowPrevious;

  /// Read from small print or next to a label word: likely a serial,
  /// type or rating rather than the register.
  final bool fromLabel;

  /// The last drum wasn't read: its digit was guessed from the history.
  /// Only offered; never disputes a digit that was read.
  final bool guessed;

  /// Every drum read in the register's layout, yet far above what the
  /// previous reading and the usual usage lead to. Of no use against a
  /// stray label (that is why such a value is scored low), but it beats a
  /// fragment of its own digits below the previous reading when that
  /// reading is the one that is wrong.
  final bool farAbove;

  /// Good enough to fill the field without asking.
  bool get isConfident =>
      sure && !doubtful && !contested && score >= confidentScore;

  /// The whole part is good enough to fill in, but the fraction was
  /// guessed or is disputed: the user types the red digits.
  bool get isWholeConfident =>
      !isConfident && !doubtful && !wholeContested && score >= confidentScore;

  /// Below it a candidate is only offered as a suggestion.
  static const confidentScore = 5.0;

  @override
  String toString() =>
      'ReadingCandidate($value, "$text", ${score.toStringAsFixed(2)}'
      '${sure ? '' : ', unsure'}${doubtful ? ', doubtful' : ''}'
      '${contested ? ', contested' : ''})';

  ReadingCandidate _with({
    double? score,
    bool? doubtful,
    bool? contested,
    bool? wholeContested,
  }) => ReadingCandidate(
    value: value,
    text: text,
    score: score ?? this.score,
    sure: sure,
    doubtful: doubtful ?? this.doubtful,
    contested: contested ?? this.contested,
    wholeContested: wholeContested ?? this.wholeContested,
    belowPrevious: belowPrevious,
    fromLabel: fromLabel,
    guessed: guessed,
    farAbove: farAbove,
  );
}

/// What a meter reading looks like, for judging candidates.
class ReadingExpectation {
  const new({
    required this.digits,
    required this.fractionDigits,
    int? maxDigits,
    this.previous,
    this.expectedUsage,
    this.serial,
  }) : maxDigits = maxDigits ?? digits;

  /// Whole-number drums of the meter.
  final int digits;

  /// Whole digits the meter may show at most: electricity displays often
  /// show one more than the meter type expects.
  final int maxDigits;

  /// Fraction drums (usually red).
  final int fractionDigits;

  /// The previous value: a reading is never below it.
  final Decimal? previous;

  /// Consumption expected since [previous], from the meter's history.
  final Decimal? expectedUsage;

  /// The meter's serial number, if known: it is printed on the dial and
  /// is never the reading.
  final String? serial;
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
  ' ', '-', '_', "'", '"', '`', '‘', '’', '*', '°', ':', ';', '(', ')', '/', //
};

/// Share of red pixels above which a character counts as a red (fraction)
/// drum: red digits on white cover about a fifth of their box, white
/// digits on red most of it, black digits none.
const redShare = 0.12;

/// Units printed right after the reading, glued to it.
final _unitSuffix = RegExp(r'(k?w\.?h|kw|m3|m³)$', caseSensitive: false);

/// A word printed before a number that is not the reading: serial and
/// type labels (No, Nr, №, S/N, Typ, IP, Kh, CL, ВСКМ…).
final _labelBefore = RegExp(
  '^(n|no|nr|n°|nº|№.*|s/?n|ser|serial|typ|type|art|id|zav|зав|fab|kh|kt|'
  r'cl|form|tel|ip|dn|вскм|сгв|ск|ксм|осв|мтк|vkw)\.?[:#№]?$',
  caseSensitive: false,
);

/// A word printed after a number that is not the reading: meter
/// constants (imp/kWh, U/kWh, rev), ratings (V, A, Hz, bar, °C).
final _labelAfter = RegExp(
  r'^(imp.*|rev.*|u/.*|r/.*|/.*|v|a|hz|°c?|c|bar|kpa|mpa|%|mm|в|а|гц)$',
  caseSensitive: false,
);

/// One element read as digits.
class _Digits {
  new(
    this.digits,
    this.separator,
    this.substitutions,
    this.box,
    this.reds,
    this.guessed, {
    required this.glyph,
    this.labeled = false,
    this.rollStep,
    this.lastBox,
  });

  final String digits;

  /// The last drum looks caught between two digits: what to add to
  /// [digits] to get the other value it may be (-1: the digit read may be
  /// the upper one, so the lower is the one before; +1: the lower digit
  /// was taken, the upper is the one after). `null` for a steady drum.
  final int? rollStep;

  /// Box of the last digit, to see another digit stacked on it.
  final OcrBox? lastBox;

  /// Position of a decimal point among [digits], if one was read.
  final int? separator;
  final int substitutions;
  final OcrBox box;

  /// For each digit, whether it is red; `null` where unknown.
  final List<bool?> reds;

  /// For each digit, whether it was a letter taken for a digit.
  final List<bool> guessed;

  /// Height of its digits in pixels, whichever way the text runs.
  final double glyph;

  /// Letters are glued to it or a label word stands next to it: a serial
  /// number, a type or a rating, not the reading.
  final bool labeled;

  /// Read across the picture's height: the picture is turned sideways to
  /// the text, so its position and joins mean little.
  bool get sideways => digits.length >= 3 && box.height > box.width;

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
        glyph: glyph,
        labeled: labeled,
        rollStep: rollStep,
        lastBox: lastBox,
      ),
  ];

  /// The same run with the last drum's other possible digit: [digits]
  /// moved by [rollStep], carrying into the drums before it. `null` for a
  /// steady drum or when it would run out of drums.
  _Digits? get otherRoll {
    final step = rollStep;
    if (step == null) return null;
    final moved = BigInt.parse(digits) + BigInt.from(step);
    final text = moved.toString();
    if (moved.isNegative || text.length > digits.length) return null;
    return _Digits(
      text.padLeft(digits.length, '0'),
      separator,
      substitutions,
      box,
      reds,
      guessed,
      glyph: glyph,
      labeled: labeled,
      rollStep: -step,
      lastBox: lastBox,
    );
  }

  /// This run marked as caught mid-roll.
  _Digits rolling(int step) => _Digits(
    digits,
    separator,
    substitutions,
    box,
    reds,
    guessed,
    glyph: glyph,
    labeled: labeled,
    rollStep: step,
    lastBox: lastBox,
  );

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

_Digits? _readElement(OcrElement element, {String? before, String? after}) {
  // Characters with their color, when the recognizer gave them one by one.
  // A drum caught between two digits comes out as both stacked in one
  // character ("23"): by the metering rule it reads as the lower one.
  var rollStep = 0;
  String symbolText(OcrSymbol s, bool last) {
    final pair = RegExp(r'^(\d)(\d)$').firstMatch(s.text);
    if (!last || pair == null) return s.text;
    final a = int.parse(pair.group(1)!);
    final b = int.parse(pair.group(2)!);
    if ((a + 1) % 10 == b) {
      rollStep = 1;
      return '$a';
    }
    if ((b + 1) % 10 == a) {
      rollStep = 1;
      return '$b';
    }
    return s.text;
  }

  var chars = element.symbols.isNotEmpty
      ? [
          for (final (i, s) in element.symbols.indexed)
            for (final c in symbolText(
              s,
              i == element.symbols.length - 1,
            ).split(''))
              (c, s.redness == null ? null : s.redness! >= redShare, s.box),
        ]
      : [for (final c in element.text.split('')) (c, null, null)];
  if (rollStep == 0 && _lastDrumRolls(element)) rollStep = -1;
  // A unit glued to the number (12345kWh) is no label.
  final unit = _unitSuffix.firstMatch(chars.map((c) => c.$1).join());
  if (unit != null && unit.start > 0) {
    chars = chars.take(chars.length - (unit.end - unit.start)).toList();
  }
  final out = StringBuffer();
  final reds = <bool?>[];
  final guessed = <bool>[];
  final heights = <double>[];
  int? separator;
  var substitutions = 0;
  var other = 0;
  for (final (char, red, box) in chars) {
    final isDigit = RegExp(r'\d').hasMatch(char);
    if (isDigit) {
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
    // A digit's box is taller than wide whichever way the text runs.
    if (isDigit && box != null) heights.add(math.max(box.width, box.height));
  }
  final digits = out.toString();
  if (digits.isEmpty) return null;
  // Mostly letters: a word, not a number.
  if (substitutions + other > digits.length - substitutions && other > 0) {
    return null;
  }
  if (substitutions > digits.length / 2) return null;
  final box = element.box;
  double glyph;
  if (heights.isNotEmpty) {
    heights.sort();
    glyph = heights[heights.length ~/ 2];
  } else {
    glyph = digits.length >= 3 && box.height > box.width
        ? box.width
        : box.height;
  }
  bool matches(RegExp label, String? word) =>
      word != null && label.hasMatch(word.trim());
  return _Digits(
    digits,
    separator == digits.length ? null : separator,
    substitutions,
    box,
    reds,
    guessed,
    glyph: glyph,
    labeled:
        other > 0 ||
        matches(_labelBefore, before) ||
        matches(_labelAfter, after),
    rollStep: rollStep == 0 ? null : rollStep,
    lastBox: [
      for (final (c, _, b) in chars)
        if (b != null && RegExp(r'\d').hasMatch(c)) b,
    ].lastOrNull,
  );
}

/// Whether the last digit of [element] is bigger than the others or off
/// their line: two digits stacked in one box, as a drum between two
/// digits shows. The line is fitted to the other digits, so tilted text
/// doesn't count as off it.
bool _lastDrumRolls(OcrElement element) {
  final digit = RegExp(r'^\d$');
  final boxes = [
    for (final s in element.symbols)
      if (digit.hasMatch(s.text)) s.box,
  ];
  if (boxes.length < 5 || !digit.hasMatch(element.symbols.last.text)) {
    return false;
  }
  double size(OcrBox b) => math.max(b.width, b.height);
  // Text running across the picture's height has its line along y.
  final vertical = element.box.height > element.box.width;
  double along(OcrBox b) => vertical ? b.centerY : b.centerX;
  double across(OcrBox b) => vertical ? b.centerX : b.centerY;
  final others = boxes.take(boxes.length - 1).toList();
  final sizes = [for (final b in others) size(b)]..sort();
  final height = sizes[sizes.length ~/ 2];
  final n = others.length;
  final meanAlong = others.map(along).reduce((a, b) => a + b) / n;
  final meanAcross = others.map(across).reduce((a, b) => a + b) / n;
  var spread = 0.0;
  var pull = 0.0;
  for (final b in others) {
    spread += math.pow(along(b) - meanAlong, 2);
    pull += (along(b) - meanAlong) * (across(b) - meanAcross);
  }
  final slope = spread > 0 ? pull / spread : 0;
  final last = boxes.last;
  final expected = meanAcross + slope * (along(last) - meanAlong);
  return height > 0 &&
      (size(last) > _stackedSize * height ||
          (across(last) - expected).abs() > _offLine * height);
}

/// A last digit this much taller than the others holds two digits.
const _stackedSize = 1.35;

/// A last digit off the line by this much of the digits' height sits
/// between two digits.
const _offLine = 0.3;

/// Numbers in one picture: elements on a row next to each other are
/// joined, since drums are often read one by one.
List<_Digits> _runs(OcrResult result) {
  final read = <_Digits>[];
  for (final line in result.lines) {
    final elements = line.elements.isEmpty
        ? [OcrElement(line.text, line.box)]
        : line.elements;
    for (final (i, e) in elements.indexed) {
      if (_readElement(
            e,
            before: i > 0 ? elements[i - 1].text : null,
            after: i + 1 < elements.length ? elements[i + 1].text : null,
          )
          case final d?) {
        read.add(d);
      }
    }
  }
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
      if (gap > 1.5 * height || current.sideways || next.sideways) {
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
        glyph: math.max(current.glyph, next.glyph),
        labeled: current.labeled || next.labeled,
        rollStep: next.rollStep,
        lastBox: next.lastBox,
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
Iterable<(Decimal, double, int, bool)> _interpret(
  _Digits run,
  ReadingExpectation e,
) sync* {
  final d = run.digits;
  final whole = e.digits;
  final most = math.max(e.maxDigits, whole);
  final fraction = e.fractionDigits;
  Decimal parse(String integer, String frac) =>
      Decimal.parse(frac.isEmpty ? integer : '$integer.$frac');

  // Black drums then red ones: the colors tell where the fraction starts,
  // even when a leading zero was lost to glare.
  if (run.colorSplit case final split?) {
    final integer = d.substring(0, split);
    final frac = d.substring(split);
    if (integer.length <= most && frac.length <= fraction) {
      yield (
        parse(integer, frac),
        frac.length == fraction ? 3.5 : 2.5,
        split,
        false,
      );
      return;
    }
  }
  // A point read early in the number is glare or a drum edge, not the
  // decimal point: read the digits by the drum layout instead.
  if (run.separator case final sep? when sep >= whole - 2) {
    final integer = d.substring(0, sep);
    var frac = d.substring(sep);
    if (frac.length > fraction) frac = frac.substring(0, fraction);
    if (integer.length <= most) {
      yield (parse(integer, frac), integer.length >= whole ? 3 : 2, sep, false);
    }
    return;
  }
  if (fraction == 0 && d.length > whole && d.length <= most) {
    // More digits than the meter type expects, as many as it may show:
    // all of them whole, or the last one a tenth the meter doesn't count.
    yield (parse(d, ''), 2, d.length, false);
    yield (parse(d.substring(0, d.length - 1), ''), 2, d.length - 1, false);
  } else if (d.length == whole + fraction) {
    yield (parse(d.substring(0, whole), d.substring(whole)), 3, whole, false);
  } else if (d.length > whole && d.length < whole + fraction) {
    yield (parse(d.substring(0, whole), d.substring(whole)), 2.5, whole, false);
  } else if (d.length == whole) {
    yield (parse(d, ''), 2, d.length, false);
  } else if (d.length < whole) {
    // Short numbers are labels (Qn 1,5, 10 bar), not readings.
    yield (parse(d, ''), d.length >= whole - 1 ? 1 : -3, d.length, false);
    // One drum short with the history at hand: the last drum, the one that
    // is turning, may be the one that's missing. Its digit is a guess: the
    // values nearest to where the usual usage leads from the previous
    // reading, the lower first on a tie. Worth less than any digit read.
    if (fraction == 0 && d.length == whole - 1 && e.previous != null) {
      final target = e.previous! + (e.expectedUsage ?? Decimal.zero);
      final guesses = [for (var k = 0; k < 10; k++) (parse('$d$k', ''), k)]
        ..removeWhere((g) => g.$1 < e.previous!)
        ..sort((a, b) {
          final byFit = (a.$1 - target).abs().compareTo((b.$1 - target).abs());
          return byFit != 0 ? byFit : a.$2.compareTo(b.$2);
        });
      for (final (value, _) in guesses.take(2)) {
        yield (value, 0.5, d.length + 1, true);
      }
    }
  } else if (fraction == 0) {
    // Too long: a red drum the meter doesn't count, a stray mark at the
    // end, or a serial number.
    yield (
      parse(d.substring(0, most), ''),
      d.length <= _longest(e) ? 2 : 0,
      most,
      false,
    );
  } else {
    // Too long: a stray mark at the end, or a serial number.
    yield (
      parse(d.substring(0, whole), d.substring(whole, whole + fraction)),
      d.length == whole + fraction + 1 ? 0.5 : -1,
      whole,
      false,
    );
  }
}

/// How well [value] follows the previous reading and the usual usage.
///
/// A value below the previous one ranks low but above a wild one: the
/// previous reading may itself be a typo, and the register's own digits
/// must still be offered rather than a stray label far above it.
double _plausibility(Decimal value, ReadingExpectation e) {
  final previous = e.previous;
  if (previous == null) return 0;
  if (value < previous) return -2.5;
  final usage = (value - previous).toDouble();
  final expected = e.expectedUsage?.toDouble();
  if (expected != null && expected > 0) {
    final ratio = usage / expected;
    if (ratio <= 3) return 3 - ratio / 2;
    return ratio > _wildUsage && usage > previous.toDouble() ? -5 : -1;
  }
  // No history yet: anything not far beyond the previous value.
  if (usage <= previous.toDouble() * 0.5 + 100) return 1.5;
  return usage > previous.toDouble() * 2 + 100 ? -5 : -1;
}

/// How much worse a value far above the previous reading scores than one
/// below it (see [_plausibility]).
const _wildPenaltyGap = 2.5;

/// Months of the usual usage beyond which a value is wild, not just high,
/// when it also more than doubles the previous reading.
const _wildUsage = 12;

/// Most digits a run may have before it looks like a serial number
/// rather than the reading. A meter counted in whole units may still show
/// up to three red drums it doesn't count; an electricity display that
/// may show more digits than the type expects (see
/// [ReadingExpectation.maxDigits]) shows one tenth at most.
int _longest(ReadingExpectation e) {
  final most = math.max(e.maxDigits, e.digits);
  if (e.fractionDigits > 0) return most + e.fractionDigits;
  return most > e.digits ? most + 1 : most + 3;
}

/// Six or more digits counting up (123456): a sample printed on the dial.
bool _countsUp(String digits) {
  if (digits.length < 6) return false;
  for (var i = 1; i < digits.length; i++) {
    if (digits.codeUnitAt(i) != digits.codeUnitAt(i - 1) + 1) return false;
  }
  return true;
}

/// Digit height, against the tallest in the picture, below which a
/// number is small print (a label), not the register.
const _smallPrint = 0.6;

/// Share of the picture's versions a value must lead to be filled in
/// without a usual usage to check it against.
const _steady = 0.3;

/// Score difference within which two whole parts are too close to call,
/// once the usual usage has scored them.
const _wholeMargin = 1.0;

/// How far below label text the register's best value may score and
/// still be offered first.
const _labelLead = 2.0;

/// Score difference within which two values are too close to call.
const _margin = 1.5;

/// Ranks the numbers in [results] (the same meter, recognized in one or
/// more versions of the picture) as readings, best first.
///
/// A candidate is only filled in when nothing speaks against it: it is
/// in the biggest digits of the picture, has no label next to it, isn't
/// much longer than the drums, fits the history, and no other value
/// scored nearly as well. Otherwise it is offered for the user to pick.
List<ReadingCandidate> pickReadingCandidates(
  List<OcrResult> results,
  ReadingExpectation expectation, {
  int limit = 5,
}) {
  final serial = expectation.serial?.replaceAll(RegExp(r'\D'), '') ?? '';
  final best = <Decimal, ReadingCandidate>{};
  final votes = <Decimal, int>{};
  // How many versions of the picture each value led, of how many had
  // digits at all.
  final leads = <Decimal, int>{};
  var versions = 0;
  // Values one of the readings left undecided (a sixth digit that may be
  // a tenth): the same value read elsewhere is no surer.
  final undecided = <Decimal>{};
  for (final result in results) {
    final runs = [
      for (final r in _runs(result))
        // The meter's own serial number is never the reading.
        if (serial.length < 4 ||
            !(r.digits.contains(serial) ||
                (r.digits.length >= 4 && serial.contains(r.digits))))
          r,
    ];
    if (runs.isEmpty) continue;
    versions++;
    ReadingCandidate? lead;
    // Values tied for the lead: a drum caught between two digits.
    final tied = <Decimal>{};
    final upright = runs.where((r) => !r.sideways);
    final tallest = (upright.isEmpty ? runs : upright)
        .map((r) => r.glyph)
        .reduce(math.max);
    final seen = <Decimal>{};
    for (final run in [
      for (final r in runs)
        for (final z in r.withLeadingZero(expectation.digits)) ...<_Digits>[
          z,
          // A last drum caught between two digits may be either.
          if (expectation.fractionDigits > 0) ?z.otherRoll,
        ],
    ]) {
      final share = tallest <= 0
          ? 0.0
          : math.min<double>(run.glyph / tallest, 1);
      final sep = run.separator;
      final tooLong = sep != null && sep >= expectation.digits - 2
          // A decimal point read: the whole part fits, and at most a few
          // decimals follow (electricity displays show tenths).
          ? sep > math.max(expectation.maxDigits, expectation.digits) ||
                run.digits.length - sep >
                    math.max(expectation.fractionDigits, 2)
          : run.digits.length > _longest(expectation);
      // A digit more than the type expects, with nothing to tell whether
      // it is whole or an uncounted tenth: only history can decide.
      final ambiguous =
          expectation.fractionDigits == 0 &&
          expectation.previous == null &&
          run.separator == null &&
          run.colorSplit == null &&
          run.digits.length > expectation.digits &&
          run.digits.length <= expectation.maxDigits;
      for (final (value, layout, fracStart, guessedLast) in _interpret(
        run,
        expectation,
      )) {
        final fractionGuessed = run.guessed
            .skip(fracStart)
            .take(expectation.fractionDigits)
            .any((g) => g);
        // Fewer fraction digits than drums: the red drums were mid-turn or
        // lost, and the ones read can't be trusted to fill the field.
        final fractionShort =
            run.digits.length - fracStart < expectation.fractionDigits;
        final size = 2 * share;
        final dx = result.width <= 0
            ? 0
            : (run.box.centerX - result.width / 2).abs() / (result.width / 2);
        final dy = result.height <= 0
            ? 0
            : (run.box.centerY - result.height / 2).abs() / (result.height / 2);
        final centrality = run.sideways ? 0.5 : 1 - (dx + dy) / 2;
        final plausibility = _plausibility(value, expectation);
        final score =
            layout +
            size +
            centrality.clamp(0, 1) -
            0.5 * run.substitutions +
            plausibility -
            (run.labeled ? 1.5 : 0) -
            (run.sideways ? 0.5 : 0);
        final candidate = ReadingCandidate(
          value: value,
          text: guessedLast
              ? value.toString().padLeft(run.digits.length + 1, '0')
              : run.digits,
          score: score,
          sure: !fractionGuessed && !fractionShort && !guessedLast,
          belowPrevious:
              expectation.previous != null && value < expectation.previous!,
          fromLabel: run.labeled || share < _smallPrint,
          guessed: guessedLast,
          farAbove: plausibility <= -5 && layout >= 3 && !run.labeled,
          doubtful:
              ambiguous ||
              guessedLast ||
              _countsUp(run.digits) ||
              run.labeled ||
              tooLong ||
              share < _smallPrint ||
              (expectation.previous != null && plausibility < 0),
        );
        // Keep the better reading of the same value; one with every
        // fraction drum read beats a partial one that scored about as well.
        double rank(ReadingCandidate c) => c.score + (c.sure ? 0.5 : 0);
        final old = best[value];
        if (old == null || rank(candidate) > rank(old)) {
          best[value] = candidate;
        }
        if (ambiguous) undecided.add(value);
        if (seen.add(value)) votes[value] = (votes[value] ?? 0) + 1;
        if (lead == null || score > lead.score + 1e-9) {
          lead = candidate;
          tied
            ..clear()
            ..add(value);
        } else if ((score - lead.score).abs() <= 1e-9) {
          tied.add(value);
        }
      }
    }
    for (final value in tied) {
      leads[value] = (leads[value] ?? 0) + 1;
    }
  }
  // Without a usual usage to check against, a value that led only a few
  // versions of the picture is a guess the recognizer itself disputes.
  bool unsteady(ReadingCandidate c) =>
      expectation.expectedUsage == null &&
      (leads[c.value] ?? 0) < _steady * versions;
  final ranked = [
    for (final MapEntry(key: value, value: c) in best.entries)
      // Read the same in several versions of the picture: more likely.
      c._with(
        score: c.score + 0.75 * math.min((votes[value] ?? 1) - 1, 2),
        doubtful: c.doubtful || undecided.contains(value),
      ),
  ]..sort((a, b) => b.score.compareTo(a.score));
  // A previous reading far under what the meter shows: the whole register
  // read in full leads, doubtful, rather than a fragment of its digits
  // that happens to lie below the previous reading.
  if (ranked.firstOrNull case final first? when first.belowPrevious) {
    final register = ranked.indexWhere(
      (c) => c.farAbove && c.score + _wildPenaltyGap > first.score,
    );
    if (register > 0) ranked.insert(0, ranked.removeAt(register));
  }
  // Label text never leads while the register itself offers a value
  // that scored not far below it.
  if (ranked.firstOrNull case final first? when first.fromLabel) {
    final register = ranked.indexWhere(
      (c) => !c.fromLabel && c.score > first.score - _labelLead,
    );
    if (register > 0) ranked.insert(0, ranked.removeAt(register));
  }
  if (expectation.fractionDigits > 0) _preferLowerDrum(ranked, expectation);
  // Another value, not just another view of the same reading, scored
  // within [margin] of [c].
  bool rivaled(ReadingCandidate c, double margin, {bool whole = false}) =>
      ranked.any(
        (o) =>
            !identical(o, c) &&
            !o.guessed &&
            o.score > c.score - margin &&
            (!whole || o.value.truncate() != c.value.truncate()) &&
            !_agree(o, c),
      );
  return [
    for (final c in ranked.take(limit))
      if (unsteady(c) ||
              rivaled(c, _margin) ||
              // The last red drum is often mid-turn: a fraction read in
              // a single version of the picture is only suggested.
              (expectation.fractionDigits > 0 &&
                  results.length > 1 &&
                  (votes[c.value] ?? 0) < 2)
          case final contested)
        c._with(
          contested: contested,
          wholeContested:
              unsteady(c) ||
              // Without fraction drums the whole part is the value.
              (expectation.fractionDigits == 0 && contested) ||
              rivaled(
                c,
                // The usual usage already ruled out far whole parts.
                expectation.expectedUsage == null ? _margin : _wholeMargin,
                whole: true,
              ),
        ),
  ];
}

/// A drum caught between two digits reads as the lower one: the next
/// hasn't arrived yet (9 before 0 reads as 9). Where two values differ by
/// one step of the last red drum and scored about the same, the lower
/// goes first; both stay close in score, so neither fills the fraction.
void _preferLowerDrum(List<ReadingCandidate> ranked, ReadingExpectation e) {
  final step = Decimal.parse('0.${'0' * (e.fractionDigits - 1)}1');
  for (var i = 0; i < ranked.length; i++) {
    final higher = ranked[i];
    final j = ranked.indexWhere(
      (c) =>
          higher.value - c.value == step &&
          !_agree(higher, c) &&
          c.score <= higher.score &&
          higher.score - c.score < _margin,
      i + 1,
    );
    if (j < 0) continue;
    ranked.insert(i, ranked.removeAt(j));
  }
}

/// Digits as they read upside down.
const _turned = {
  '0': '0',
  '1': '1',
  '2': '2',
  '5': '5',
  '6': '9',
  '8': '8',
  '9': '6',
};

/// Whether [a] and [b] are the same reading seen differently, so they
/// don't dispute each other: the same digits split another way, with a
/// guessed leading zero, read upside down, or with fewer fraction digits.
bool _agree(ReadingCandidate a, ReadingCandidate b) {
  bool same(String x, String y) =>
      x == y ||
      x.replaceFirst(RegExp('^0+'), '') == y.replaceFirst(RegExp('^0+'), '') ||
      (x.length == y.length &&
          x.substring(1) == y.substring(1) &&
          (x[0] == '0' || y[0] == '0'));
  final turned = [for (final c in a.text.split('').reversed) _turned[c] ?? '?']
      .join();
  if (same(a.text, b.text) || same(turned, b.text)) return true;
  final (short, long) = a.text.length < b.text.length ? (a, b) : (b, a);
  return !short.sure &&
      short.value.truncate() == long.value.truncate() &&
      long.value.toString().startsWith(short.value.toString());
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
