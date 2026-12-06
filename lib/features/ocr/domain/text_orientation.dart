import 'dart:math' as math;

import 'package:pay_rent/features/ocr/domain/ocr_text.dart';

/// Lines with fewer digits say little about how the digits run.
const _minDigits = 3;

/// How far from level (or from upside down, which the app reads anyway)
/// text has to lean to be worth turning: the recognizer copes with less.
const minDeskew = 8.0;

/// Which way the meter's digits run in the upright crop the [results] were
/// read from, in degrees clockwise from left to right: 0 is level, 90
/// reads top to bottom, 180 is upside down, and any value in between is a
/// meter photographed at a slant. `null` when no line with digits says,
/// or the lines disagree.
///
/// The recognizer reports each line's direction along with its text. Only
/// the picture that holds most digits counts, since the others may be the
/// same crop turned the wrong way, read as noise.
double? textAngle(List<OcrResult> results) {
  double? best;
  var bestWeight = 0.0;
  for (final result in results) {
    var x = 0.0;
    var y = 0.0;
    var weight = 0.0;
    for (final line in result.lines) {
      final angle = line.angle;
      if (angle == null) continue;
      final digits = RegExp('[0-9]').allMatches(line.text).length;
      if (digits < _minDigits) continue;
      final radians = (angle - result.turn) * math.pi / 180;
      x += digits * math.cos(radians);
      y += digits * math.sin(radians);
      weight += digits;
    }
    if (weight <= bestWeight) continue;
    // Lines that point every which way average out to nothing.
    if (math.sqrt(x * x + y * y) < 0.7 * weight) continue;
    bestWeight = weight;
    best = math.atan2(y, x) * 180 / math.pi;
  }
  return best;
}

/// By how many degrees clockwise a crop whose digits run at [angle] (see
/// [textAngle]) should be turned to make them level, or `null` when they
/// already run level or upside down, which the app reads as they are.
double? deskewOf(double? angle) {
  if (angle == null) return null;
  final fromLevel = math.min(angle.abs(), 180 - angle.abs());
  if (fromLevel < minDeskew) return null;
  return -angle;
}
