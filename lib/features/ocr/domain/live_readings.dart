import 'dart:collection';

import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

/// What the live camera reads, settled over its last few looks.
///
/// One look at a preview frame is often off by a digit; the same value
/// read in a row of looks is likely right, so the looks vote together, the
/// way the versions of one photo do.
class LiveReadings {
  new(this.expectation, {this.window = 4});

  final ReadingExpectation expectation;

  /// How many recent looks vote.
  final int window;

  final _looks = Queue<List<OcrResult>>();
  var _candidates = const <ReadingCandidate>[];

  /// Looks in a row that came to the same best value.
  var _streak = 0;

  /// The candidates after the last look, best first.
  List<ReadingCandidate> get candidates => _candidates;

  /// How sure the last look leaves the reading. A value counts as sure
  /// only once two looks in a row agree on it, so a stray misread doesn't
  /// flash up as the answer.
  LiveState get state {
    final state = liveStateOf(_candidates);
    if (_streak >= 2 || state == LiveState.searching) return state;
    return LiveState.unsure;
  }

  /// The candidates after one more look, best first. A look without a
  /// single digit means the camera moved away: older looks are dropped.
  List<ReadingCandidate> add(List<OcrResult> look) {
    if (!_hasDigits(look)) {
      clear();
      return _candidates;
    }
    _looks.addLast(look);
    while (_looks.length > window) {
      _looks.removeFirst();
    }
    final previous = _candidates.firstOrNull?.value;
    _candidates = pickReadingCandidates(
      [for (final l in _looks) ...l],
      expectation,
      limit: 3,
    );
    final best = _candidates.firstOrNull?.value;
    _streak = best == null ? 0 : (best == previous ? _streak + 1 : 1);
    return _candidates;
  }

  /// Forgets every look, as when the frame moved.
  void clear() {
    _looks.clear();
    _candidates = const [];
    _streak = 0;
  }

  static final _digit = RegExp('[0-9]');

  static bool _hasDigits(List<OcrResult> look) =>
      look.any((r) => r.lines.any((line) => _digit.hasMatch(line.text)));
}

/// How sure a live reading is, for what the camera screen shows.
enum LiveState {
  /// Nothing that looks like the meter's digits yet.
  searching,

  /// A value, but not one to fill in on its own.
  unsure,

  /// The whole part is sure; the red digits will be typed.
  partial,

  /// Sure enough to fill the field.
  sure,
}

/// The state [candidates] put the camera in.
LiveState liveStateOf(List<ReadingCandidate> candidates) {
  final best = candidates.firstOrNull;
  if (best == null) return LiveState.searching;
  if (best.isConfident) return LiveState.sure;
  if (best.isWholeConfident) return LiveState.partial;
  return LiveState.unsure;
}
