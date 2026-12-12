import 'package:decimal/decimal.dart';

/// Drums the drum model reads: the black ones (whole cubic meters), then
/// the red ones (tenths, hundredths, thousandths of a cubic meter).
const int drumBlack = 5;
const int drumRed = 3;
const int drumCount = drumBlack + drumRed;

/// What the drum model read off the register's strip: a digit for each of
/// the [drumCount] drums, with how sure the model is of each.
class DrumReading {
  const new({required this.digits, required this.confidences})
    : assert(digits.length == drumCount, 'one digit for each drum'),
      assert(confidences.length == drumCount, 'one confidence per drum');

  /// Reads a digit off each drum's ten probabilities (softmax rows).
  factory fromProbabilities(List<List<double>> probabilities) {
    assert(probabilities.length == drumCount, 'a row for each drum');
    final digits = <int>[];
    final confidences = <double>[];
    for (final row in probabilities) {
      var best = 0;
      for (var i = 1; i < row.length; i++) {
        if (row[i] > row[best]) best = i;
      }
      digits.add(best);
      confidences.add(row[best]);
    }
    return DrumReading(digits: digits, confidences: confidences);
  }

  /// One digit (0–9) for each drum, left to right.
  final List<int> digits;

  /// The probability of each digit: how sure the model is of it.
  final List<double> confidences;

  /// At or above it a digit was right in practically every case on the
  /// training set's held-out photos; between 0.7 and 0.9 about nine in ten.
  static const sureConfidence = 0.9;

  bool _sure(int from, int to) =>
      confidences.getRange(from, to).every((c) => c >= sureConfidence);

  /// Every drum is read with confidence.
  bool get isSure => _sure(0, drumCount);

  /// The black drums are read with confidence.
  bool get isWholeSure => _sure(0, drumBlack);

  /// The average confidence: tells an upright strip from an upside-down one.
  double get meanConfidence =>
      confidences.reduce((a, b) => a + b) / confidences.length;

  /// The digits with a point before the red ones, `?` for a drum that is
  /// not sure: `01127.65?`.
  String get text {
    final b = StringBuffer();
    for (var i = 0; i < drumCount; i++) {
      if (i == drumBlack) b.write('.');
      b.write(confidences[i] >= sureConfidence ? digits[i] : '?');
    }
    return b.toString();
  }

  /// The whole part and the fraction as numbers, as read, without regard to
  /// confidence.
  Decimal get value {
    final whole = digits.take(drumBlack).join();
    final fraction = digits.skip(drumBlack).join();
    return Decimal.parse('$whole.$fraction');
  }

  @override
  String toString() => 'DrumReading($text)';
}
