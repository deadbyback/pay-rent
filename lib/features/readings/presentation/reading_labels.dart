import 'package:decimal/decimal.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/l10n/l10n.dart';

extension ReadingLabels on AppLocalizations {
  /// Short warning of a meter row whose usage is far from its usual.
  String monthAnomaly(UsageAnomaly anomaly) => switch (anomaly) {
    UsageAnomaly.high => monthAnomalyHigh,
    UsageAnomaly.low => monthAnomalyLow,
  };

  String readingSourceName(ReadingSource source) => switch (source) {
    ReadingSource.manual => readingSourceManual,
    ReadingSource.ocr => readingSourceOcr,
    ReadingSource.ocrEdited => readingSourceOcrEdited,
  };

  String readingDateErrorMessage(ReadingDateError error) => switch (error) {
    ReadingDateError.beforeStart => readingDateBeforeStart,
    ReadingDateError.inFuture => readingDateInFuture,
    ReadingDateError.duplicate => readingDateDuplicate,
  };

  /// [compared] is the neighbouring value the reading conflicts with.
  String readingValueErrorMessage(
    ReadingValueError error,
    Meter meter, {
    Decimal? compared,
  }) {
    final shown = compared == null ? '' : formatDecimal(compared, localeName);
    return switch (error) {
      ReadingValueError.missing => numberInvalid,
      ReadingValueError.negative => readingErrorNegative,
      ReadingValueError.tooManyDigits => readingErrorTooManyDigits(
        meter.digits,
      ),
      ReadingValueError.tooManyFractionDigits =>
        readingErrorTooManyFractionDigits(meter.fractionDigits),
      ReadingValueError.belowPrevious => readingBelowPrevious(shown),
      ReadingValueError.aboveNext => readingAboveNext(shown),
    };
  }

  /// `+4.2 m³`.
  String usageWithUnit(Decimal usage, String unit) =>
      '${formatUsage(usage, localeName)} ${unitLabel(unit)}';
}
