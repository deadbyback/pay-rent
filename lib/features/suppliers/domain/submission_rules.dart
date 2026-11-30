import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/suppliers/domain/submission.dart';

/// A reading as suppliers take it: whole units, without the red drums.
/// Gas, water and electricity operators all ask for whole numbers.
String submittedValue(Decimal value) => value.floor().toBigInt().toString();

/// Where a meter stands with its supplier.
enum SubmissionState {
  /// No reading taken since the meter was installed.
  noReading,

  /// The latest reading is not sent and the supplier takes readings now.
  due,

  /// The latest reading is not sent; the window opens later.
  notSent,

  /// The latest reading is sent.
  sent,
}

/// What the meter detail screen shows about sending readings.
class SubmissionStatus {
  const new({
    required this.state,
    required this.windowStart,
    required this.windowEnd,
    this.reading,
    this.submission,
  });

  final SubmissionState state;

  /// The reading to send, or the one that was sent.
  final Reading? reading;

  /// The submission of [reading], when it is sent.
  final Submission? submission;

  /// The window open now, or the next one.
  final DateTime windowStart;
  final DateTime windowEnd;
}

/// Status of [meter] on [today]. [readings] are oldest first,
/// [submissions] of this meter in any order. `null` without a supplier.
SubmissionStatus? submissionStatusOf({
  required Meter meter,
  required List<Reading> readings,
  required List<Submission> submissions,
  required DateTime today,
}) {
  final supplier = meter.supplier;
  if (supplier == null) return null;
  final window = supplier.window.current(today);
  final latest = readings.lastOrNull;
  final submission = latest == null
      ? null
      : submissions.where((s) => s.readingId == latest.id).firstOrNull;
  return SubmissionStatus(
    state: switch ((latest, submission)) {
      (null, _) => SubmissionState.noReading,
      (_, _?) => SubmissionState.sent,
      _ when supplier.window.isOpen(today) => SubmissionState.due,
      _ => SubmissionState.notSent,
    },
    reading: latest,
    submission: submission,
    windowStart: window.start,
    windowEnd: window.end,
  );
}
